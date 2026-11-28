package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.NotificationRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface NotificationRepository extends JpaRepository<NotificationRecord, Long> {
    List<NotificationRecord> findByHospitalIdAndPatientIdOrderByCreatedAtDesc(Long hospitalId, Long patientId);
}
