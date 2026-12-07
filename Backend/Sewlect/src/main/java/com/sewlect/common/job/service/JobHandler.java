package com.sewlect.common.job.service;

import com.sewlect.common.job.domain.JobAvailability;
import com.sewlect.common.job.domain.JobParameters;
import com.sewlect.common.job.enums.JobParameter;

import java.util.Map;
import java.util.Set;

public interface JobHandler {

    String type();

    default String conflictGroup() {
        return type();
    }

    String labelKey();

    Set<JobParameter> acceptedParameters();

    default JobAvailability availability() {
        return JobAvailability.AVAILABLE;
    }

    default void validate(JobParameters parameters, Map<String, String> fieldErrors) {
    }

    long total(JobParameters parameters);

    void run(JobContext context);
}
