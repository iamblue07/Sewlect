package com.sewlect.common.ai.domain;

import java.util.Map;

public record JevRequest(
        Map<String, Object> state,
        Map<String, JevQuestion> questions
) {
}
