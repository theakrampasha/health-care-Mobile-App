package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Appointment;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {
    Optional<Appointment> findByIdAndHospitalId(Long id, Long hospitalId);
    Optional<Appointment> findByHospitalIdAndIdempotencyKey(Long hospitalId, String idempotencyKey);
    List<Appointment> findByHospitalIdAndPatientIdOrderByAppointmentDateDescSlotTimeDesc(Long hospitalId, Long patientId);
    List<Appointment> findByHospitalIdAndDoctorIdAndAppointmentDateOrderBySlotTimeAsc(Long hospitalId, Long doctorId, LocalDate date);
    long countByHospitalIdAndDoctorIdAndAppointmentDate(Long hospitalId, Long doctorId, LocalDate date);
}
