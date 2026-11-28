package com.akram.mediconnect.service;

import com.akram.mediconnect.entity.Hospital;
import com.akram.mediconnect.repository.HospitalRepository;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.LocalDate;
import java.util.Map;

@Component
public class AutomationScheduler {

    private final HospitalRepository hospitalRepository;
    private final AutomationEngineService automationEngineService;

    public AutomationScheduler(
            HospitalRepository hospitalRepository,
            AutomationEngineService automationEngineService) {
        this.hospitalRepository = hospitalRepository;
        this.automationEngineService = automationEngineService;
    }

    @Scheduled(cron = "0 0 * * * *")
    public void runHourlyReminderCheck() {
        for (Hospital h : hospitalRepository.findByActiveTrue()) {
            automationEngineService.dispatchEvent(
                    h.getId(),
                    "APPOINTMENT_REMINDER_DUE",
                    Map.of("date", LocalDate.now().toString())
            );
        }
    }

    @Scheduled(cron = "0 0 21 * * *")
    public void runDailyClosingReport() {
        for (Hospital h : hospitalRepository.findByActiveTrue()) {
            automationEngineService.dispatchEvent(
                    h.getId(),
                    "DAILY_HOSPITAL_CLOSING",
                    Map.of("date", LocalDate.now().toString())
            );
        }
    }
}
