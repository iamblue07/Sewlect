package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;
import com.sewlect.common.job.service.JobContext;
import com.sewlect.common.job.service.JobHandler;

import java.util.Map;
import java.util.Set;
import java.util.function.Consumer;

public class TestJobHandler implements JobHandler {

    private final String type;
    private final String conflictGroup;
    private final Consumer<JobContext> body;
    private JobAvailability availability = JobAvailability.AVAILABLE;

    public TestJobHandler(String type, String conflictGroup, Consumer<JobContext> body) {
        this.type = type;
        this.conflictGroup = conflictGroup;
        this.body = body;
    }

    @Override
    public String type() {
        return type;
    }

    @Override
    public String conflictGroup() {
        return conflictGroup;
    }

    @Override
    public String labelKey() {
        return "admin.job.test";
    }

    @Override
    public Set<JobParameter> acceptedParameters() {
        return Set.of(JobParameter.LIMIT);
    }

    @Override
    public void validate(JobParameters parameters, Map<String, String> fieldErrors) {
        if (parameters.limit() != null && parameters.limit() > 1000) {
            fieldErrors.put(JobParameter.LIMIT.fieldName(), "must be at most 1000");
        }
    }

    public TestJobHandler withAvailability(JobAvailability availability) {
        this.availability = availability;
        return this;
    }

    @Override
    public JobAvailability availability() {
        return availability;
    }

    @Override
    public long total(JobParameters parameters) {
        return parameters.limitOr(100);
    }

    @Override
    public void run(JobContext context) {
        body.accept(context);
    }
}
