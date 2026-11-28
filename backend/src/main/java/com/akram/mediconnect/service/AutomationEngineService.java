package com.akram.mediconnect.service;

import com.akram.mediconnect.entity.AutomationExecution;
import com.akram.mediconnect.entity.AutomationRule;
import com.akram.mediconnect.entity.NotificationRecord;
import com.akram.mediconnect.entity.WaitingListEntry;
import com.akram.mediconnect.repository.AutomationExecutionRepository;
import com.akram.mediconnect.repository.AutomationRuleRepository;
import com.akram.mediconnect.repository.NotificationRepository;
import com.akram.mediconnect.repository.WaitingListRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;

@Service
public class AutomationEngineService {

    private final AutomationRuleRepository ruleRepository;
    private final AutomationExecutionRepository executionRepository;
    private final NotificationRepository notificationRepository;
    private final WaitingListRepository waitingListRepository;

    public AutomationEngineService(
            AutomationRuleRepository ruleRepository,
            AutomationExecutionRepository executionRepository,
            NotificationRepository notificationRepository,
            WaitingListRepository waitingListRepository) {
        this.ruleRepository = ruleRepository;
        this.executionRepository = executionRepository;
        this.notificationRepository = notificationRepository;
        this.waitingListRepository = waitingListRepository;
    }

    @Transactional
    public void dispatchEvent(Long hospitalId, String triggerEvent, Map<String, Object> payload) {
        List<AutomationRule> rules = ruleRepository
                .findByHospitalIdAndTriggerEventAndEnabledTrue(hospitalId, triggerEvent);

        for (AutomationRule rule : rules) {
            AutomationExecution exec = new AutomationExecution();
            exec.setHospitalId(hospitalId);
            exec.setRuleId(rule.getId());
            exec.setTriggerEvent(triggerEvent);
            exec.setPayloadJson(payload.toString());

            if (rule.isRequiresHumanApproval()) {
                exec.setStatus("PENDING_APPROVAL");
                executionRepository.save(exec);
                continue;
            }

            try {
                executeRuleAction(hospitalId, triggerEvent, payload);
                exec.setStatus("SUCCESS");
            } catch (Exception ex) {
                exec.setStatus("FAILED");
                exec.setLastError(ex.getMessage());
            }
            executionRepository.save(exec);
        }
    }

    private void executeRuleAction(Long hospitalId, String triggerEvent, Map<String, Object> payload) {
        switch (triggerEvent) {
            case "APPOINTMENT_CREATED" -> {
                Long patientId = toLong(payload.get("patientId"));
                Long appointmentId = toLong(payload.get("appointmentId"));
                String bookingCode = String.valueOf(payload.getOrDefault("bookingCode", ""));
                NotificationRecord notif = new NotificationRecord();
                notif.setHospitalId(hospitalId);
                notif.setPatientId(patientId);
                notif.setAppointmentId(appointmentId);
                notif.setTitle("Appointment Confirmed (" + bookingCode + ")");
                notif.setBody("Your appointment is confirmed. Token: " + payload.getOrDefault("tokenNumber", ""));
                notificationRepository.save(notif);
            }
            case "APPOINTMENT_SLOT_RELEASED" -> {
                Long doctorId = toLong(payload.get("doctorId"));
                LocalDate date = LocalDate.parse(String.valueOf(payload.get("date")));
                if (doctorId != null) {
                    List<WaitingListEntry> waiting = waitingListRepository
                            .findByHospitalIdAndDoctorIdAndPreferredDateAndStatusOrderByCreatedAtAsc(
                                    hospitalId, doctorId, date, "WAITING");
                    if (!waiting.isEmpty()) {
                        WaitingListEntry first = waiting.get(0);
                        first.setStatus("OFFERED");
                        waitingListRepository.save(first);

                        NotificationRecord notif = new NotificationRecord();
                        notif.setHospitalId(hospitalId);
                        notif.setPatientId(first.getPatientId());
                        notif.setTitle("Earlier Slot Available!");
                        notif.setBody("A slot opened up on " + date + ". Please confirm to book.");
                        notificationRepository.save(notif);
                    }
                }
            }
            default -> {
                // Other workflows (reminders, queue alerts, daily closing report) logged via execution audit.
            }
        }
    }

    private Long toLong(Object val) {
        if (val instanceof Number n) return n.longValue();
        if (val == null) return null;
        return Long.parseLong(val.toString());
    }
}
