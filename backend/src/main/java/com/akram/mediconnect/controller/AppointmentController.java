package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Appointment;
import com.akram.mediconnect.security.UserPrincipal;
import com.akram.mediconnect.service.AppointmentService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/appointments")
public class AppointmentController {

    private final AppointmentService appointmentService;

    public AppointmentController(AppointmentService appointmentService) {
        this.appointmentService = appointmentService;
    }

    public record BookAppointmentRequest(
            @NotNull Long patientId,
            @NotNull Long doctorId,
            @NotNull Long slotId,
            String bookingChannel,
            String idempotencyKey,
            String notes
    ) {}

    public record RescheduleRequest(@NotNull Long newSlotId) {}

    @PostMapping
    public Appointment book(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody BookAppointmentRequest req) {
        return appointmentService.bookAppointment(
                principal.getHospitalId(),
                principal.getUserId(),
                req.patientId(),
                req.doctorId(),
                req.slotId(),
                req.bookingChannel(),
                req.idempotencyKey(),
                req.notes());
    }

    @GetMapping("/patient/{patientId}")
    public List<Appointment> listForPatient(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long patientId) {
        return appointmentService.getPatientAppointments(principal.getHospitalId(), patientId);
    }

    @PostMapping("/{appointmentId}/cancel")
    public Appointment cancel(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long appointmentId) {
        return appointmentService.cancelAppointment(
                principal.getHospitalId(), principal.getUserId(), appointmentId);
    }

    @PutMapping("/{appointmentId}/reschedule")
    public Appointment reschedule(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long appointmentId,
            @Valid @RequestBody RescheduleRequest req) {
        return appointmentService.rescheduleAppointment(
                principal.getHospitalId(), principal.getUserId(), appointmentId, req.newSlotId());
    }
}
