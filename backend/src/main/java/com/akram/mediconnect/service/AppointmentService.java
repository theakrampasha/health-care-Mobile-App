package com.akram.mediconnect.service;

import com.akram.mediconnect.entity.*;
import com.akram.mediconnect.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class AppointmentService {

    private final AppointmentRepository appointmentRepository;
    private final AppointmentSlotRepository slotRepository;
    private final DoctorRepository doctorRepository;
    private final PatientRepository patientRepository;
    private final AuditLogRepository auditLogRepository;
    private final AutomationEngineService automationEngineService;

    public AppointmentService(
            AppointmentRepository appointmentRepository,
            AppointmentSlotRepository slotRepository,
            DoctorRepository doctorRepository,
            PatientRepository patientRepository,
            AuditLogRepository auditLogRepository,
            AutomationEngineService automationEngineService) {
        this.appointmentRepository = appointmentRepository;
        this.slotRepository = slotRepository;
        this.doctorRepository = doctorRepository;
        this.patientRepository = patientRepository;
        this.auditLogRepository = auditLogRepository;
        this.automationEngineService = automationEngineService;
    }

    @Transactional
    public Appointment bookAppointment(
            Long hospitalId,
            Long actorUserId,
            Long patientId,
            Long doctorId,
            Long slotId,
            String channel,
            String idempotencyKey,
            String notes) {

        if (idempotencyKey != null && !idempotencyKey.isBlank()) {
            Optional<Appointment> existing = appointmentRepository
                    .findByHospitalIdAndIdempotencyKey(hospitalId, idempotencyKey);
            if (existing.isPresent()) {
                return existing.get();
            }
        }

        Patient patient = patientRepository.findByIdAndHospitalId(patientId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("Patient not found in hospital"));

        Doctor doctor = doctorRepository.findByIdAndHospitalId(doctorId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("Doctor not found in hospital"));

        AppointmentSlot slot = slotRepository.findByIdAndHospitalIdForUpdate(slotId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("Slot not found"));

        if (!slot.getDoctorId().equals(doctor.getId())) {
            throw new IllegalArgumentException("Slot does not belong to selected doctor");
        }
        if (!"AVAILABLE".equals(slot.getStatus())) {
            throw new IllegalStateException("Selected slot is no longer available");
        }

        slot.setStatus("BOOKED");
        slotRepository.save(slot);

        long countToday = appointmentRepository.countByHospitalIdAndDoctorIdAndAppointmentDate(
                hospitalId, doctorId, slot.getSlotDate());
        String tokenNumber = "T-" + String.format("%02d", countToday + 1);
        String bookingCode = "APT-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();

        Appointment appt = new Appointment();
        appt.setBookingCode(bookingCode);
        appt.setHospitalId(hospitalId);
        appt.setBranchId(doctor.getBranchId());
        appt.setPatientId(patient.getId());
        appt.setDoctorId(doctor.getId());
        appt.setSlotId(slot.getId());
        appt.setAppointmentDate(slot.getSlotDate());
        appt.setSlotTime(slot.getStartTime());
        appt.setTokenNumber(tokenNumber);
        appt.setStatus("CONFIRMED");
        appt.setBookingChannel(channel != null ? channel : "MANUAL");
        appt.setConsultationFee(doctor.getConsultationFee());
        appt.setIdempotencyKey(idempotencyKey);
        appt.setNotes(notes);

        Appointment saved = appointmentRepository.save(appt);
        auditLogRepository.save(new AuditLog(
                hospitalId, actorUserId, "APPOINTMENT_BOOKED", "Appointment",
                saved.getBookingCode(), "Slot " + slot.getId() + " via " + saved.getBookingChannel()));
        automationEngineService.dispatchEvent(hospitalId, "APPOINTMENT_CREATED", Map.of(
                "appointmentId", saved.getId(),
                "patientId", saved.getPatientId(),
                "bookingCode", saved.getBookingCode(),
                "tokenNumber", saved.getTokenNumber()));
        return saved;
    }

    @Transactional
    public Appointment cancelAppointment(Long hospitalId, Long actorUserId, Long appointmentId) {
        Appointment appt = appointmentRepository.findByIdAndHospitalId(appointmentId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("Appointment not found"));

        if ("CANCELLED".equals(appt.getStatus())) {
            return appt;
        }

        AppointmentSlot slot = slotRepository.findByIdAndHospitalIdForUpdate(appt.getSlotId(), hospitalId)
                .orElseThrow(() -> new IllegalStateException("Associated slot missing"));
        slot.setStatus("AVAILABLE");
        slotRepository.save(slot);

        appt.setStatus("CANCELLED");
        Appointment saved = appointmentRepository.save(appt);
        auditLogRepository.save(new AuditLog(
                hospitalId, actorUserId, "APPOINTMENT_CANCELLED", "Appointment",
                saved.getBookingCode(), "Released slot " + slot.getId()));
        automationEngineService.dispatchEvent(hospitalId, "APPOINTMENT_SLOT_RELEASED", Map.of(
                "doctorId", saved.getDoctorId(),
                "slotId", slot.getId(),
                "date", saved.getAppointmentDate().toString()));
        return saved;
    }

    @Transactional
    public Appointment rescheduleAppointment(
            Long hospitalId, Long actorUserId, Long appointmentId, Long newSlotId) {
        Appointment appt = appointmentRepository.findByIdAndHospitalId(appointmentId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("Appointment not found"));

        AppointmentSlot oldSlot = slotRepository.findByIdAndHospitalIdForUpdate(appt.getSlotId(), hospitalId)
                .orElseThrow(() -> new IllegalStateException("Old slot missing"));
        AppointmentSlot newSlot = slotRepository.findByIdAndHospitalIdForUpdate(newSlotId, hospitalId)
                .orElseThrow(() -> new IllegalArgumentException("New slot not found"));

        if (!"AVAILABLE".equals(newSlot.getStatus())) {
            throw new IllegalStateException("Target slot is not available");
        }

        oldSlot.setStatus("AVAILABLE");
        newSlot.setStatus("BOOKED");
        slotRepository.save(oldSlot);
        slotRepository.save(newSlot);

        appt.setSlotId(newSlot.getId());
        appt.setAppointmentDate(newSlot.getSlotDate());
        appt.setSlotTime(newSlot.getStartTime());
        appt.setStatus("RESCHEDULED");
        Appointment saved = appointmentRepository.save(appt);

        auditLogRepository.save(new AuditLog(
                hospitalId, actorUserId, "APPOINTMENT_RESCHEDULED", "Appointment",
                saved.getBookingCode(), "Moved to slot " + newSlot.getId()));
        return saved;
    }

    public List<Appointment> getPatientAppointments(Long hospitalId, Long patientId) {
        return appointmentRepository
                .findByHospitalIdAndPatientIdOrderByAppointmentDateDescSlotTimeDesc(hospitalId, patientId);
    }
}
