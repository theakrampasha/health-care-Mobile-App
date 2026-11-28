package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.KnowledgeDocument;
import com.akram.mediconnect.entity.Subscription;
import com.akram.mediconnect.repository.*;
import com.akram.mediconnect.security.UserPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1")
public class AnalyticsAndAdminController {

    private final AppointmentRepository appointmentRepository;
    private final AutomationRuleRepository ruleRepository;
    private final AutomationExecutionRepository executionRepository;
    private final KnowledgeDocumentRepository knowledgeRepository;
    private final SubscriptionRepository subscriptionRepository;

    public AnalyticsAndAdminController(
            AppointmentRepository appointmentRepository,
            AutomationRuleRepository ruleRepository,
            AutomationExecutionRepository executionRepository,
            KnowledgeDocumentRepository knowledgeRepository,
            SubscriptionRepository subscriptionRepository) {
        this.appointmentRepository = appointmentRepository;
        this.ruleRepository = ruleRepository;
        this.executionRepository = executionRepository;
        this.knowledgeRepository = knowledgeRepository;
        this.subscriptionRepository = subscriptionRepository;
    }

    @GetMapping("/analytics/command-center")
    public Map<String, Object> commandCenterSummary(@AuthenticationPrincipal UserPrincipal principal) {
        Long hid = principal.getHospitalId();
        return Map.of(
                "hospitalId", hid,
                "totalAutomationRules", ruleRepository.findByHospitalId(hid).size(),
                "totalAutomationExecutions", executionRepository.findByHospitalIdOrderByExecutedAtDesc(hid).size(),
                "totalAppointments", appointmentRepository.count(),
                "activeAgents", 15
        );
    }

    @GetMapping("/knowledge-documents")
    public List<KnowledgeDocument> listKnowledge(@AuthenticationPrincipal UserPrincipal principal) {
        return knowledgeRepository.findByHospitalIdAndApprovedTrue(principal.getHospitalId());
    }

    @GetMapping("/subscriptions/my")
    public Subscription mySubscription(@AuthenticationPrincipal UserPrincipal principal) {
        return subscriptionRepository.findByHospitalId(principal.getHospitalId())
                .orElseThrow(() -> new IllegalArgumentException("Subscription not found"));
    }
}
