package com.akram.mediconnect.security;

import org.springframework.security.core.GrantedAuthority;
import java.util.Collection;

public class UserPrincipal {
    private final Long userId;
    private final Long hospitalId;
    private final String subject;
    private final Collection<? extends GrantedAuthority> authorities;

    public UserPrincipal(
            Long userId,
            Long hospitalId,
            String subject,
            Collection<? extends GrantedAuthority> authorities) {
        this.userId = userId;
        this.hospitalId = hospitalId;
        this.subject = subject;
        this.authorities = authorities;
    }

    public Long getUserId() { return userId; }
    public Long getHospitalId() { return hospitalId; }
    public String getSubject() { return subject; }
    public Collection<? extends GrantedAuthority> getAuthorities() { return authorities; }
}
