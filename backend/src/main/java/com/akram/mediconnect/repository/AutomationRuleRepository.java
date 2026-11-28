package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.AutomationRule;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface AutomationRuleRepository extends JpaRepository<AutomationRule, Long> {
    List<AutomationRule> findByHospitalId(Long hospitalId);
    List<AutomationRule> findByHospitalIdAndTriggerEventAndEnabledTrue(Long hospitalId, String triggerEvent);
    Optional<AutomationRule> findByIdAndHospitalId(Long id, Long hospitalId);
}
