package com.akram.mediconnect.controller;

import com.akram.mediconnect.entity.AutomationExecution;
import com.akram.mediconnect.entity.AutomationRule;
import com.akram.mediconnect.repository.AutomationExecutionRepository;
import com.akram.mediconnect.repository.AutomationRuleRepository;
import com.akram.mediconnect.security.UserPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/automations")
public class AutomationController {

    private final AutomationRuleRepository ruleRepository;
    private final AutomationExecutionRepository executionRepository;

    public AutomationController(
            AutomationRuleRepository ruleRepository,
            AutomationExecutionRepository executionRepository) {
        this.ruleRepository = ruleRepository;
        this.executionRepository = executionRepository;
    }

    @GetMapping
    public List<AutomationRule> listRules(@AuthenticationPrincipal UserPrincipal principal) {
        return ruleRepository.findByHospitalId(principal.getHospitalId());
    }

    @PatchMapping("/{ruleId}/toggle")
    public AutomationRule toggleRule(
            @AuthenticationPrincipal UserPrincipal principal,
            @PathVariable Long ruleId,
            @RequestParam boolean enabled) {
        AutomationRule rule = ruleRepository.findByIdAndHospitalId(ruleId, principal.getHospitalId())
                .orElseThrow(() -> new IllegalArgumentException("Automation rule not found"));
        rule.setEnabled(enabled);
        return ruleRepository.save(rule);
    }

    @GetMapping("/executions")
    public List<AutomationExecution> listExecutions(@AuthenticationPrincipal UserPrincipal principal) {
        return executionRepository.findByHospitalIdOrderByExecutedAtDesc(principal.getHospitalId());
    }
}
