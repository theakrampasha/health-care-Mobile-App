package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.WaitingListEntry;
import com.akram.mediconnect.repository.WaitingListRepository;
import com.akram.mediconnect.security.UserPrincipal;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/v1/waiting-list")
public class WaitingListController {

    private final WaitingListRepository waitingListRepository;

    public WaitingListController(WaitingListRepository waitingListRepository) {
        this.waitingListRepository = waitingListRepository;
    }

    public record JoinWaitingListRequest(
            @NotNull Long patientId,
            @NotNull Long doctorId,
            @NotNull LocalDate preferredDate
    ) {}

    @PostMapping
    public WaitingListEntry join(
            @AuthenticationPrincipal UserPrincipal principal,
            @Valid @RequestBody JoinWaitingListRequest req) {
        WaitingListEntry entry = new WaitingListEntry();
        entry.setHospitalId(principal.getHospitalId());
        entry.setPatientId(req.patientId());
        entry.setDoctorId(req.doctorId());
        entry.setPreferredDate(req.preferredDate());
        return waitingListRepository.save(entry);
    }
}
