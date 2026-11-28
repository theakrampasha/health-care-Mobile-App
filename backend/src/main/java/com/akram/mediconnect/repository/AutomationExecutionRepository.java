package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.AutomationExecution;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface AutomationExecutionRepository extends JpaRepository<AutomationExecution, Long> {
    List<AutomationExecution> findByHospitalIdOrderByExecutedAtDesc(Long hospitalId);
    Optional<AutomationExecution> findByIdAndHospitalId(Long id, Long hospitalId);
}
