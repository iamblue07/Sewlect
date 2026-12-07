package com.sewlect.admin.dto;

import com.sewlect.common.ai.enums.AiModelRole;

import java.util.List;

public record ModelRoleResponse(
        AiModelRole role,
        String activeModel,
        boolean selectable,
        List<String> allowedModels
) {
}
