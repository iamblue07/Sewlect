package com.sewlect.admin.support;

import com.sewlect.admin.dto.AdminUserResponse;
import com.sewlect.admin.dto.EmbeddingShadowResponse;
import com.sewlect.catalog.domain.EmbeddingShadowStatus;
import com.sewlect.common.time.support.UtcInstants;
import com.sewlect.identity.domain.UserSummary;
import org.springframework.stereotype.Component;

@Component
public class AdminResponseMapper {

    public AdminUserResponse toUser(UserSummary user, long completedTryons) {
        return new AdminUserResponse(user.id(), user.email(), user.displayName(), user.role(),
                UtcInstants.fromUtc(user.createdAt()), completedTryons, user.freeTryonUsed());
    }

    public EmbeddingShadowResponse toShadow(EmbeddingShadowStatus status) {
        return new EmbeddingShadowResponse(status.model(), status.previousActive(), status.filled(), status.total(),
                status.indexReady(), status.complete());
    }
}
