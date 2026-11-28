package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Payment;
import org.springframework.data.jpa.repository.JpaRepository;

public interface PaymentRepository extends JpaRepository<Payment, Long> {
}
