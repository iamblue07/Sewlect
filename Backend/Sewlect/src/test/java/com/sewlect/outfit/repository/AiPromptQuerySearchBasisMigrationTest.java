package com.sewlect.outfit.repository;

import com.sewlect.common.config.CommonBeansConfig;
import com.sewlect.common.persistence.config.JpaAuditingConfig;
import com.sewlect.identity.entity.User;
import com.sewlect.identity.enums.Role;
import com.sewlect.identity.repository.UserRepository;
import com.sewlect.outfit.entity.AiPromptQuery;
import com.sewlect.outfit.enums.AiPromptQueryStatus;
import com.sewlect.outfit.enums.PromptSearchBasis;
import com.sewlect.support.AbstractPostgresIntegrationTest;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.data.jpa.test.autoconfigure.DataJpaTest;
import org.springframework.context.annotation.Import;

import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@DataJpaTest
@Import({JpaAuditingConfig.class, CommonBeansConfig.class})
class AiPromptQuerySearchBasisMigrationTest extends AbstractPostgresIntegrationTest {

    @Autowired
    private AiPromptQueryRepository aiPromptQueryRepository;
    @Autowired
    private UserRepository userRepository;
    @Autowired
    private EntityManager entityManager;

    private User user;

    @BeforeEach
    void setUp() {
        user = userRepository.save(User.builder()
                .email("prompt-" + UUID.randomUUID() + "@example.com")
                .passwordHash("{noop}irrelevant")
                .role(Role.USER)
                .build());
    }

    @Test
    void rowWrittenWithoutASearchBasis_defaultsToTailored() {
        UUID id = UUID.randomUUID();
        entityManager.createNativeQuery("""
                        INSERT INTO ai_prompt_queries (id, user_id, raw_prompt, match_profile, status, model, created_at)
                        VALUES (:id, :userId, 'a row from before V22', true, 'SUCCESS', 'some-model', now())
                        """)
                .setParameter("id", id)
                .setParameter("userId", user.getId())
                .executeUpdate();
        entityManager.clear();

        assertThat(aiPromptQueryRepository.findById(id).orElseThrow().getSearchBasis())
                .isEqualTo(PromptSearchBasis.TAILORED);
    }

    @Test
    void everySearchBasis_roundTripsThroughTheColumn() {
        for (PromptSearchBasis basis : PromptSearchBasis.values()) {
            UUID id = aiPromptQueryRepository.save(AiPromptQuery.builder()
                    .user(user)
                    .rawPrompt("asdf")
                    .matchProfile(false)
                    .status(AiPromptQueryStatus.SUCCESS)
                    .searchBasis(basis)
                    .model("some-model")
                    .build()).getId();
            entityManager.flush();
            entityManager.clear();

            assertThat(aiPromptQueryRepository.findById(id).orElseThrow().getSearchBasis()).isEqualTo(basis);
        }
    }
}
