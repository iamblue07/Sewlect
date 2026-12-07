package com.sewlect.admin.dto;

import java.util.List;

public record AdminModelsResponse(
        List<ModelRoleResponse> roles,
        String guardModel,
        EmbeddingShadowResponse shadow
) {
}
