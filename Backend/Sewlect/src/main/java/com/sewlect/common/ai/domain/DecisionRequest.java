package com.sewlect.common.ai.domain;

import java.util.Map;

public record DecisionRequest(
        Map<String, Object> state,
        Map<String, DecisionQuestion> questions
) {
}
