package com.example.crm.phase7;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Service layer for PrivacyRequest (Phase 7). */
@Service
@Transactional
public class PrivacyRequestService {

    private final PrivacyRequestRepository repository;

    public PrivacyRequestService(PrivacyRequestRepository repository) {
        this.repository = repository;
    }

    public PrivacyRequest create(PrivacyRequest entity) {
        return repository.save(entity);
    }

    public Optional<PrivacyRequest> findById(UUID id) {
        return repository.findById(id);
    }

    public List<PrivacyRequest> findByOrganizationIdAndStatus(UUID organizationId, String status) {
        return repository.findByOrganizationIdAndStatus(organizationId, status);
    }

    public PrivacyRequest findBySubjectIdAndType(UUID subjectId, String subjectType) {
        return repository.findBySubjectIdAndSubjectType(subjectId, subjectType);
    }

    public PrivacyRequest updateStatus(UUID id, String newStatus) {
        Optional<PrivacyRequest> opt = repository.findById(id);
        if (opt.isPresent()) {
            PrivacyRequest entity = opt.get();
            entity.setStatus(newStatus);
            if (newStatus.equalsIgnoreCase("COMPLETED") || newStatus.equalsIgnoreCase("REJECTED")) {
                entity.setResolvedAt(java.time.Instant.now());
            }
            return repository.save(entity);
        }
        return null;
    }
}
