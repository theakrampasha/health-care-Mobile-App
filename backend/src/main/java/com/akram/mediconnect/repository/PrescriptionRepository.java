package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Prescription;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface PrescriptionRepository extends JpaRepository<Prescription, Long> {
    List<Prescription> findByHospitalIdAndPatientId(Long hospitalId, Long patientId);
    Optional<Prescription> findByIdAndHospitalId(Long id, Long hospitalId);
}
