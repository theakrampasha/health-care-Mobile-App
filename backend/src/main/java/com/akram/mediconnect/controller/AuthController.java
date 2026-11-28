package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.entity.Role;
import com.akram.mediconnect.entity.User;
import com.akram.mediconnect.repository.PatientRepository;
import com.akram.mediconnect.repository.RoleRepository;
import com.akram.mediconnect.repository.UserRepository;
import com.akram.mediconnect.security.JwtService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.Set;

@RestController
@RequestMapping("/api/v1/auth")
public class AuthController {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PatientRepository patientRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    public AuthController(
            UserRepository userRepository,
            RoleRepository roleRepository,
            PatientRepository patientRepository,
            PasswordEncoder passwordEncoder,
            JwtService jwtService) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.patientRepository = patientRepository;
        this.passwordEncoder = passwordEncoder;
        this.jwtService = jwtService;
    }

    public record RegisterRequest(
            @NotNull Long hospitalId,
            @NotBlank String fullName,
            @NotBlank String phone,
            String email,
            @NotBlank String password
    ) {}

    public record LoginRequest(
            @NotNull Long hospitalId,
            @NotBlank String phone,
            @NotBlank String password
    ) {}

    @PostMapping("/register")
    @Transactional
    public Map<String, Object> register(@Valid @RequestBody RegisterRequest req) {
        userRepository.findByHospitalIdAndPhone(req.hospitalId(), req.phone())
                .ifPresent(u -> {
                    throw new IllegalStateException("Phone already registered in this hospital");
                });

        Role patientRole = roleRepository.findByName("ROLE_PATIENT")
                .orElseThrow(() -> new IllegalStateException("ROLE_PATIENT not initialized"));

        User user = new User();
        user.setHospitalId(req.hospitalId());
        user.setFullName(req.fullName());
        user.setPhone(req.phone());
        user.setEmail(req.email());
        user.setPasswordHash(passwordEncoder.encode(req.password()));
        user.setRoles(Set.of(patientRole));
        User savedUser = userRepository.save(user);

        Patient patient = new Patient();
        patient.setHospitalId(req.hospitalId());
        patient.setUserId(savedUser.getId());
        patient.setFullName(req.fullName());
        patient.setPhone(req.phone());
        patient.setEmail(req.email());
        Patient savedPatient = patientRepository.save(patient);

        List<String> roles = List.of("ROLE_PATIENT");
        String token = jwtService.generateToken(savedUser.getId(), req.hospitalId(), req.phone(), roles);

        return Map.of(
                "accessToken", token,
                "userId", savedUser.getId(),
                "patientId", savedPatient.getId(),
                "hospitalId", req.hospitalId(),
                "fullName", savedUser.getFullName(),
                "roles", roles
        );
    }

    @PostMapping("/login")
    public Map<String, Object> login(@Valid @RequestBody LoginRequest req) {
        User user = userRepository.findByHospitalIdAndPhone(req.hospitalId(), req.phone())
                .orElseThrow(() -> new IllegalArgumentException("Invalid credentials"));

        if (!passwordEncoder.matches(req.password(), user.getPasswordHash())) {
            throw new IllegalArgumentException("Invalid credentials");
        }

        List<String> roles = user.getRoles().stream().map(Role::getName).toList();
        String token = jwtService.generateToken(user.getId(), user.getHospitalId(), user.getPhone(), roles);

        return Map.of(
                "accessToken", token,
                "userId", user.getId(),
                "hospitalId", user.getHospitalId(),
                "fullName", user.getFullName(),
                "roles", roles
        );
    }
}
