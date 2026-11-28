package com.akram.mediconnect.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "automation_rules")
public class AutomationRule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "hospital_id", nullable = false)
    private Long hospitalId;

    @Column(nullable = false, length = 150)
    private String name;

    @Column(name = "trigger_event", nullable = false, length = 80)
    private String triggerEvent;

    @Column(name = "conditions_json", nullable = false, length = 1000)
    private String conditionsJson = "{}";

    @Column(name = "actions_json", nullable = false, length = 1000)
    private String actionsJson = "[]";

    @Column(name = "responsible_agent", nullable = false, length = 80)
    private String responsibleAgent;

    @Column(nullable = false)
    private boolean enabled = true;

    @Column(name = "requires_human_approval", nullable = false)
    private boolean requiresHumanApproval = false;

    @Column(name = "retry_max_attempts", nullable = false)
    private int retryMaxAttempts = 3;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    public Long getId() { return id; }
    public Long getHospitalId() { return hospitalId; }
    public void setHospitalId(Long hospitalId) { this.hospitalId = hospitalId; }
    public String getName() { return name; }
    public void setName(String name) { this.name = name; }
    public String getTriggerEvent() { return triggerEvent; }
    public void setTriggerEvent(String triggerEvent) { this.triggerEvent = triggerEvent; }
    public String getConditionsJson() { return conditionsJson; }
    public String getActionsJson() { return actionsJson; }
    public String getResponsibleAgent() { return responsibleAgent; }
    public boolean isEnabled() { return enabled; }
    public void setEnabled(boolean enabled) { this.enabled = enabled; }
    public boolean isRequiresHumanApproval() { return requiresHumanApproval; }
    public int getRetryMaxAttempts() { return retryMaxAttempts; }
}
