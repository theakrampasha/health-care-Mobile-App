package com.akram.mediconnect.entity;

import jakarta.persistence.*;
import java.time.LocalDate;

@Entity
@Table(name = "subscriptions")
public class Subscription {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "hospital_id", nullable = false, unique = true)
    private Long hospitalId;

    @Column(name = "plan_name", nullable = false, length = 60)
    private String planName;

    @Column(nullable = false, length = 30)
    private String status = "ACTIVE";

    @Column(name = "expires_at", nullable = false)
    private LocalDate expiresAt;

    @Column(name = "ai_monthly_quota", nullable = false)
    private int aiMonthlyQuota = 10000;

    public Long getId() { return id; }
    public Long getHospitalId() { return hospitalId; }
    public void setHospitalId(Long hospitalId) { this.hospitalId = hospitalId; }
    public String getPlanName() { return planName; }
    public void setPlanName(String planName) { this.planName = planName; }
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public LocalDate getExpiresAt() { return expiresAt; }
    public void setExpiresAt(LocalDate expiresAt) { this.expiresAt = expiresAt; }
    public int getAiMonthlyQuota() { return aiMonthlyQuota; }
    public void setAiMonthlyQuota(int aiMonthlyQuota) { this.aiMonthlyQuota = aiMonthlyQuota; }
}
