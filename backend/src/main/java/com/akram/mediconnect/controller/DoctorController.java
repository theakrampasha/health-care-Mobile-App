package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.AppointmentSlot;
import com.akram.mediconnect.entity.Doctor;
import com.akram.mediconnect.repository.AppointmentSlotRepository;
import com.akram.mediconnect.repository.DoctorRepository;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.util.List;

@RestController
@RequestMapping("/api/v1/doctors")
public class DoctorController {

    private final DoctorRepository doctorRepository;
    private final AppointmentSlotRepository slotRepository;

    public DoctorController(
            DoctorRepository doctorRepository,
            AppointmentSlotRepository slotRepository) {
        this.doctorRepository = doctorRepository;
        this.slotRepository = slotRepository;
    }

    @GetMapping
    public List<Doctor> listDoctors(
            @RequestParam Long hospitalId,
            @RequestParam(required = false) Long departmentId) {
        if (departmentId != null) {
            return doctorRepository.findByHospitalIdAndDepartmentIdAndActiveTrue(hospitalId, departmentId);
        }
        return doctorRepository.findByHospitalIdAndActiveTrue(hospitalId);
    }

    @GetMapping("/{doctorId}/slots")
    public List<AppointmentSlot> listAvailableSlots(
            @PathVariable Long doctorId,
            @RequestParam Long hospitalId,
            @RequestParam(required = false) LocalDate date) {
        LocalDate targetDate = date != null ? date : LocalDate.now();
        return slotRepository.findByHospitalIdAndDoctorIdAndSlotDateAndStatusOrderByStartTimeAsc(
                hospitalId, doctorId, targetDate, "AVAILABLE");
    }
}
