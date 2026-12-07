package com.sewlect.common.ai.repository;

import com.sewlect.common.ai.entity.AiModelSetting;
import com.sewlect.common.ai.enums.AiModelRole;
import org.springframework.data.jpa.repository.JpaRepository;

public interface AiModelSettingRepository extends JpaRepository<AiModelSetting, AiModelRole> {
}
