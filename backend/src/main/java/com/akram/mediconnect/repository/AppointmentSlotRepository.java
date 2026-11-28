package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.AppointmentSlot;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface AppointmentSlotRepository extends JpaRepository<AppointmentSlot, Long> {
    List<AppointmentSlot> findByHospitalIdAndDoctorIdAndSlotDateAndStatusOrderByStartTimeAsc(
            Long hospitalId, Long doctorId, LocalDate slotDate, String status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM AppointmentSlot s WHERE s.id = :slotId AND s.hospitalId = :hospitalId")
    Optional<AppointmentSlot> findByIdAndHospitalIdForUpdate(
            @Param("slotId") Long slotId, @Param("hospitalId") Long hospitalId);
}
