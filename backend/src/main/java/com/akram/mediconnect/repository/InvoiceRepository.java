package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.Invoice;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;

public interface InvoiceRepository extends JpaRepository<Invoice, Long> {
    Optional<Invoice> findByIdAndHospitalId(Long id, Long hospitalId);
}
