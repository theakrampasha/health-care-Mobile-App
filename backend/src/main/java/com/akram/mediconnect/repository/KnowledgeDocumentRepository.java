package com.akram.mediconnect.repository;

import com.akram.mediconnect.entity.KnowledgeDocument;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface KnowledgeDocumentRepository extends JpaRepository<KnowledgeDocument, Long> {
    List<KnowledgeDocument> findByHospitalIdAndApprovedTrue(Long hospitalId);
}
