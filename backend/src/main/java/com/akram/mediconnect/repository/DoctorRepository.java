package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Doctor;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface DoctorRepository extends JpaRepository<Doctor, Long> {
    List<Doctor> findByHospitalIdAndActiveTrue(Long hospitalId);
    List<Doctor> findByHospitalIdAndDepartmentIdAndActiveTrue(Long hospitalId, Long departmentId);
    Optional<Doctor> findByIdAndHospitalId(Long id, Long hospitalId);
}
