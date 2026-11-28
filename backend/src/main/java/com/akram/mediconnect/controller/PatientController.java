package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.repository.PatientRepository;
import com.akram.mediconnect.security.UserPrincipal;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/patients")
public class PatientController {

    private final PatientRepository patientRepository;

    public PatientController(PatientRepository patientRepository) {
        this.patientRepository = patientRepository;
    }

    public record ResolvePatientRequest(
            @NotBlank String fullName,
            @NotBlank String phone,
            String email
    ) {}

    @GetMapping("/me")
    public Patient getMyProfile(@AuthenticationPrincipal UserPrincipal principal) {
        return patientRepository.findByHospitalIdAndPhone(principal.getHospitalId(), principal.getSubject())
                .orElseThrow(() -> new IllegalArgumentException("Patient profile not found"));
    }

    @PostMapping("/resolve-or-register")
    public Patient resolveOrRegister(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody ResolvePatientRequest req) {
        return patientRepository.findByHospitalIdAndPhone(principal.getHospitalId(), req.phone())
                .orElseGet(() -> {
                    Patient p = new Patient();
                    p.setHospitalId(principal.getHospitalId());
                    p.setFullName(req.fullName());
                    p.setPhone(req.phone());
                    p.setEmail(req.email());
                    return patientRepository.save(p);
                });
    }
}
