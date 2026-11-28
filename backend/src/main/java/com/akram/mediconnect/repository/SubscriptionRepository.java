package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Subscription;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface SubscriptionRepository extends JpaRepository<Subscription, Long> {
    Optional<Subscription> findByHospitalId(Long hospitalId);
}
