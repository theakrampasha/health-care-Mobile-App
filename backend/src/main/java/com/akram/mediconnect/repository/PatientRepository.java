package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface PatientRepository extends JpaRepository<Patient, Long> {
    Optional<Patient> findByHospitalIdAndPhone(Long hospitalId, String phone);
    Optional<Patient> findByIdAndHospitalId(Long id, Long hospitalId);
    List<Patient> findByHospitalId(Long hospitalId);
}
