package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Prescription;
import com.akram.mediconnect.repository.PrescriptionRepository;
import com.akram.mediconnect.security.UserPrincipal;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/prescriptions")
public class PrescriptionController {

    private final PrescriptionRepository prescriptionRepository;

    public PrescriptionController(PrescriptionRepository prescriptionRepository) {
        this.prescriptionRepository = prescriptionRepository;
    }

    public record CreatePrescriptionRequest(
            @NotNull Long appointmentId,
            @NotNull Long doctorId,
            @NotNull Long patientId,
            String diagnosisSummary,
            String instructions,
            boolean aiDraft
    ) {}

    @PostMapping
    public Prescription create(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody CreatePrescriptionRequest req) {
        Prescription rx = new Prescription();
        rx.setHospitalId(principal.getHospitalId());
        rx.setAppointmentId(req.appointmentId());
        rx.setDoctorId(req.doctorId());
        rx.setPatientId(req.patientId());
        rx.setDiagnosisSummary(req.diagnosisSummary());
        rx.setInstructions(req.instructions());
        rx.setAiDraft(req.aiDraft());
        // AI-generated drafts always require explicit doctor approval.
        rx.setApprovedByDoctor(false);
        return prescriptionRepository.save(rx);
    }

    @PostMapping("/{id}/approve")
    @PreAuthorize("hasRole('DOCTOR')")
    public Prescription approve(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long id) {
        Prescription rx = prescriptionRepository.findByIdAndHospitalId(id, principal.getHospitalId())
                .orElseThrow(() -> new IllegalArgumentException("Prescription not found"));
        rx.setApprovedByDoctor(true);
        return prescriptionRepository.save(rx);
    }

    @GetMapping("/patient/{patientId}")
    public List<Prescription> listForPatient(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long patientId) {
        return prescriptionRepository.findByHospitalIdAndPatientId(principal.getHospitalId(), patientId);
    }
}
