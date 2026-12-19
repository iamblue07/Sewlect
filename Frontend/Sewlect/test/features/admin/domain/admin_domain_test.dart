import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_kind.dart';
import 'package:sewlect/features/admin/domain/enums/admin_job_status.dart';
import 'package:sewlect/features/admin/domain/enums/admin_section.dart';
import 'package:sewlect/features/admin/domain/enums/audit_attribute.dart';
import 'package:sewlect/features/admin/domain/enums/audit_check.dart';
import 'package:sewlect/features/admin/domain/enums/audit_verdict.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';
import 'package:sewlect/features/admin/presentation/state/audit_queue_state.dart';

import '../../../helpers/fake_admin.dart';

void main() {
  group('job status', () {
    test('active ones are still working', () {
      expect(
        [
          for (final s in AdminJobStatus.values)
            if (s.active) s,
        ],
        [
          AdminJobStatus.queued,
          AdminJobStatus.running,
          AdminJobStatus.cancelling,
        ],
      );
    });

    test('only a job that has not ended can be cancelled', () {
      expect(
        [
          for (final s in AdminJobStatus.values)
            if (s.canCancel) s,
        ],
        [
          AdminJobStatus.queued,
          AdminJobStatus.running,
          AdminJobStatus.interrupted,
        ],
      );
    });

    test('an interrupted or failed job can be resumed', () {
      expect(
        [
          for (final s in AdminJobStatus.values)
            if (s.canResume) s,
        ],
        [AdminJobStatus.failed, AdminJobStatus.interrupted],
      );
    });

    test('an unknown wire value is unknown', () {
      expect(AdminJobStatus.fromWire('PAUSED'), AdminJobStatus.unknown);
      expect(AdminJobStatus.fromWire(''), AdminJobStatus.unknown);
      expect(AdminJobStatus.fromWire('RUNNING'), AdminJobStatus.running);
    });

    test('an unknown job type is unknown', () {
      expect(AdminJobKind.fromWire('NEW'), AdminJobKind.unknown);
      expect(
        AdminJobKind.fromWire('CLEAR_OUTFIT_CACHE'),
        AdminJobKind.clearOutfitCache,
      );
    });
  });

  group('sections', () {
    test('every job type belongs to exactly one section', () {
      for (final kind in AdminJobKind.values) {
        final owners = [
          for (final section in AdminSection.values)
            if (section.kinds.contains(kind)) section,
        ];
        expect(owners.length, lessThanOrEqualTo(1), reason: kind.name);
      }
    });

    test('the new types land in their sections', () {
      expect(AdminSection.of(AdminJobKind.auditPinRepair), AdminSection.audit);
      expect(
        AdminSection.of(AdminJobKind.wearProfile),
        AdminSection.outfitFacts,
      );
    });

    test('Users has no jobs, and the console ends with it', () {
      expect(AdminSection.users.kinds, isEmpty);
      expect(AdminSection.values.last, AdminSection.users);
      expect(
        AdminSection.values.indexOf(AdminSection.outfitFacts),
        AdminSection.values.indexOf(AdminSection.audit) + 1,
      );
    });

    test('a list of wire types finds its section', () {
      expect(
        AdminSection.fromWireTypes(AdminSection.audit.wireTypes),
        AdminSection.audit,
      );
      expect(
        AdminSection.fromWireTypes('WEAR_PROFILE'),
        AdminSection.outfitFacts,
      );
    });

    test('the new types read from the wire, and wear profiling uses AI', () {
      expect(
        AdminJobKind.fromWire('AUDIT_PIN_REPAIR'),
        AdminJobKind.auditPinRepair,
      );
      expect(AdminJobKind.fromWire('WEAR_PROFILE'), AdminJobKind.wearProfile);
      expect(AdminJobKind.wearProfile.usesAi, isTrue);
      expect(AdminJobKind.auditPinRepair.usesAi, isFalse);
    });
  });

  group('job', () {
    test('progress is the share processed', () {
      expect(testJob(total: 200, processed: 50).progress, 0.25);
    });

    test('a finished job is complete', () {
      expect(
        testJob(status: AdminJobStatus.succeeded, processed: 90).progress,
        1,
      );
    });

    test('an empty job has no progress and never divides by zero', () {
      expect(testJob(total: 0, processed: 0).progress, 0);
    });

    test('progress never passes one', () {
      expect(testJob(total: 10, processed: 14).progress, 1);
    });

    test('the fingerprint moves with progress, failures and status', () {
      final job = testJob();

      expect(job.fingerprint, job.copyWith().fingerprint);
      expect(job.fingerprint, isNot(job.copyWith(processed: 41).fingerprint));
      expect(job.fingerprint, isNot(job.copyWith(failed: 1).fingerprint));
      expect(
        job.fingerprint,
        isNot(job.copyWith(status: AdminJobStatus.cancelling).fingerprint),
      );
    });
  });

  group('embedding shadow', () {
    test('there is none without a model', () {
      expect(testModels().shadow.exists, isFalse);
      expect(testModels().shadow.canActivate, isFalse);
    });

    test('it can be activated only when full and indexed', () {
      expect(testShadow.canActivate, isTrue);
      expect(testShadow.copyWith(complete: false).canActivate, isFalse);
      expect(testShadow.copyWith(indexReady: false).canActivate, isFalse);
    });

    test('after activation it can only be rolled back', () {
      final after = testShadow.copyWith(previousActive: true);

      expect(after.canActivate, isFalse);
      expect(after.canRollBack, isTrue);
      expect(testShadow.canRollBack, isFalse);
    });

    test('progress is the share filled', () {
      expect(
        const EmbeddingShadow(
          previousActive: false,
          filled: 25,
          total: 100,
          indexReady: false,
          complete: false,
          model: 'm',
        ).progress,
        0.25,
      );
    });
  });

  group('audits', () {
    test('every verdict but retire can be swiped', () {
      expect(AuditVerdict.retire.swipeable, isFalse);
      expect(AuditVerdict.fix.swipeable, isTrue);
      expect(AuditVerdict.review.swipeable, isTrue);
    });

    test('only the article type moves the category', () {
      expect(
        [
          for (final a in AuditAttribute.values)
            if (a.movesCategory) a,
        ],
        [AuditAttribute.articleType],
      );
    });

    test('low checks are the ones under their threshold', () {
      final audit = testAudit();

      expect(audit.lowChecks, [AuditCheck.gender, AuditCheck.baseColour]);
      expect(audit.notOneItem, isFalse);
      expect(audit.nameDoesNotMatch, isFalse);
    });

    test('only suggestions that change something are changes', () {
      final audit = testAudit(
        suggestions: [
          testSuggestion(),
          testSuggestion(
            attribute: AuditAttribute.usage,
            current: 'Casual',
            suggested: 'Casual',
          ),
        ],
      );

      expect(audit.changes.map((s) => s.attribute), [AuditAttribute.gender]);
    });

    test('a fresh draft sends every change as suggested', () {
      final audit = testAudit();

      expect(const AuditDraft().changesFor(audit), {
        AuditAttribute.gender: 'Women',
        AuditAttribute.baseColour: 'Navy Blue',
      });
    });

    test('a draft leaves out what is switched off', () {
      final audit = testAudit();

      expect(const AuditDraft(off: {AuditAttribute.gender}).changesFor(audit), {
        AuditAttribute.baseColour: 'Navy Blue',
      });
    });

    test('a draft sends the edited value instead of the suggestion', () {
      final audit = testAudit();

      expect(
        const AuditDraft(edits: {AuditAttribute.baseColour: 'Black'})
            .changesFor(audit),
        {AuditAttribute.gender: 'Women', AuditAttribute.baseColour: 'Black'},
      );
    });

    test('a draft with everything off sends nothing', () {
      final audit = testAudit();

      expect(
        const AuditDraft(
          off: {AuditAttribute.gender, AuditAttribute.baseColour},
        ).changesFor(audit),
        isEmpty,
      );
    });
  });
}
