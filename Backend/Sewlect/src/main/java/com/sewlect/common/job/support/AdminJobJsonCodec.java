package com.sewlect.common.job.support;

import com.sewlect.common.job.domain.JobItemError;
import com.sewlect.common.job.domain.JobParameters;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;
import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Component
@AllArgsConstructor
public class AdminJobJsonCodec {

    private static final TypeReference<List<JobItemError>> ERRORS_TYPE = new TypeReference<>() {
    };
    private static final TypeReference<LinkedHashMap<String, Long>> SUMMARY_TYPE = new TypeReference<>() {
    };

    private final JsonMapper jsonMapper;

    public String encodeParameters(JobParameters parameters) {
        return jsonMapper.writeValueAsString(parameters);
    }

    public JobParameters decodeParameters(String json) {
        return jsonMapper.readValue(json, JobParameters.class);
    }

    public String encodeErrors(List<JobItemError> errors) {
        return jsonMapper.writeValueAsString(errors);
    }

    public List<JobItemError> decodeErrors(String json) {
        return jsonMapper.readValue(json, ERRORS_TYPE);
    }

    public String encodeSummary(Map<String, Long> summary) {
        return jsonMapper.writeValueAsString(summary);
    }

    public Map<String, Long> decodeSummary(String json) {
        return jsonMapper.readValue(json, SUMMARY_TYPE);
    }
}
