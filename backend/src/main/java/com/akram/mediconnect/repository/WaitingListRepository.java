package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.WaitingListEntry;
import org.springframework.data.jpa.repository.JpaRepository;
import java.time.LocalDate;
import java.util.List;

public interface WaitingListRepository extends JpaRepository<WaitingListEntry, Long> {
    List<WaitingListEntry> findByHospitalIdAndDoctorIdAndPreferredDateAndStatusOrderByCreatedAtAsc(
            Long hospitalId, Long doctorId, LocalDate preferredDate, String status);
}
