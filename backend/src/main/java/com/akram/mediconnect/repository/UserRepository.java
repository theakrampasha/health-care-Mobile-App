package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Patient;
import com.akram.mediconnect.entity.Role;
import com.akram.mediconnect.entity.User;
import com.akram.mediconnect.entity.AuditLog;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    Optional<User> findByHospitalIdAndPhone(Long hospitalId, String phone);
}
