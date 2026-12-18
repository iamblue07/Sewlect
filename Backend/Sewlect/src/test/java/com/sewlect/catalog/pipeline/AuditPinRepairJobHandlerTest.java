package com.sewlect.catalog.pipeline;

import com.sewlect.catalog.domain.ProductPinRepair;
import com.sewlect.catalog.enums.OpenRowPinRepair;
import com.sewlect.catalog.service.AuditPinRepairService;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.support.RecordingJobContext;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class AuditPinRepairJobHandlerTest {

    private static final UUID FIRST = new UUID(0, 0);

    @Mock
    private AuditPinRepairService repairService;

    private AuditPinRepairJobHandler handler;

    @BeforeEach
    void setUp() {
        handler = new AuditPinRepairJobHandler(repairService);
    }

    @Test
    void describesItself() {
        assertThat(handler.type()).isEqualTo("AUDIT_PIN_REPAIR");
        assertThat(handler.conflictGroup()).isEqualTo(CatalogAuditJobHandler.CONFLICT_GROUP);
        assertThat(handler.labelKey()).isEqualTo("admin.job.auditPinRepair");
        assertThat(handler.acceptedParameters()).containsExactly(JobParameter.DRY_RUN);
    }

    @Test
    void run_anItemFailure_isRecordedAndTheRestContinues() {
        UUID broken = new UUID(0, 1);
        UUID fine = new UUID(0, 2);
        UUID row = new UUID(0, 3);
        when(repairService.findProductsToRestore(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE))
                .thenReturn(List.of(broken, fine));
        when(repairService.findProductsToRestore(fine, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        when(repairService.repairProduct(eq(broken), anyBoolean(), any())).thenThrow(new IllegalStateException("boom"));
        when(repairService.repairProduct(eq(fine), anyBoolean(), any())).thenReturn(new ProductPinRepair(true, 0, 1));
        when(repairService.findOpenRowsToTrim(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of(row));
        when(repairService.findOpenRowsToTrim(row, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        when(repairService.repairOpenRow(eq(row), anyBoolean(), any())).thenReturn(OpenRowPinRepair.UNCHANGED);
        RecordingJobContext context = new RecordingJobContext(parameters(false), 3);

        handler.run(context);

        assertThat(context.errorSubjects()).containsExactly(broken.toString());
        assertThat(context.processed()).isEqualTo(2);
        assertThat(context.failed()).isEqualTo(1);
        assertThat(context.summary()).containsOnly(
                Map.entry(AuditPinRepairJobHandler.PRODUCTS_RESTORED, 1L),
                Map.entry(AuditPinRepairJobHandler.APPLIED_ROWS_DISMISSED, 1L));
        assertThat(context.checkpoint()).contains("OPEN_ROWS:" + row);
    }

    @Test
    void run_passesDryRunAndTheStarterToEveryRepair() {
        UUID product = new UUID(0, 1);
        when(repairService.findProductsToRestore(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of(product));
        when(repairService.findProductsToRestore(product, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        when(repairService.repairProduct(eq(product), eq(true), any())).thenReturn(ProductPinRepair.NOTHING);
        when(repairService.findOpenRowsToTrim(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        RecordingJobContext context = new RecordingJobContext(parameters(true), 1);

        handler.run(context);

        verify(repairService).repairProduct(product, true, context.startedBy());
        assertThat(context.summary()).isEmpty();
    }

    @Test
    void run_anUnreadableCheckpoint_startsFromTheBeginning() {
        when(repairService.findProductsToRestore(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        when(repairService.findOpenRowsToTrim(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());

        handler.run(new RecordingJobContext(parameters(false), 0).withCheckpoint("garbage"));

        verify(repairService).findProductsToRestore(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE);
    }

    @Test
    void run_aProductsCheckpoint_resumesAfterIt() {
        UUID last = new UUID(0, 9);
        when(repairService.findProductsToRestore(last, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());
        when(repairService.findOpenRowsToTrim(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of());

        handler.run(new RecordingJobContext(parameters(false), 0).withCheckpoint("PRODUCTS:" + last));

        verify(repairService, never()).findProductsToRestore(eq(FIRST), anyInt());
    }

    @Test
    void run_cancelled_stopsBeforeTheOpenRows() {
        UUID product = new UUID(0, 1);
        when(repairService.findProductsToRestore(FIRST, AuditPinRepairJobHandler.CHUNK_SIZE)).thenReturn(List.of(product));
        when(repairService.repairProduct(eq(product), anyBoolean(), any())).thenReturn(ProductPinRepair.NOTHING);
        RecordingJobContext context = new RecordingJobContext(parameters(false), 5).cancelAfterReports(1);

        handler.run(context);

        verify(repairService, never()).findOpenRowsToTrim(any(), anyInt());
    }

    @Test
    void total_addsBothPhases() {
        when(repairService.countProductsToRestore()).thenReturn(4L);
        when(repairService.countOpenRowsToTrim()).thenReturn(3L);

        assertThat(handler.total(parameters(false))).isEqualTo(7);
    }

    private static JobParameters parameters(boolean dryRun) {
        return new JobParameters(null, null, null, null, null, null, dryRun, null);
    }
}
