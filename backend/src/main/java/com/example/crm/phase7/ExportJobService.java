package com.example.crm.phase7;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Service layer for ExportJob (Phase 7). */
@Service
@Transactional
public class ExportJobService {

    private final ExportJobRepository repository;

    public ExportJobService(ExportJobRepository repository) {
        this.repository = repository;
    }

    public ExportJob create(ExportJob entity) {
        return repository.save(entity);
    }

    public Optional<ExportJob> findById(UUID id) {
        return repository.findById(id);
    }

    public List<ExportJob> findByOrganizationIdAndStatus(UUID organizationId, String status) {
        return repository.findByOrganizationIdAndStatus(organizationId, status);
    }

    public ExportJob findByLeadId(UUID leadId) {
        return repository.findByLeadId(leadId);
    }

    public List<ExportJob> allByOrganization(UUID organizationId) {
        return repository.allByOrganization(organizationId); // custom query via @Query could be added later
    }

    public ExportJob updateStatus(UUID id, String newStatus) {
        Optional<ExportJob> opt = repository.findById(id);
        if (opt.isPresent()) {
            ExportJob entity = opt.get();
            entity.setStatus(newStatus);
            if (newStatus.equalsIgnoreCase("COMPLETED")) {
                entity.setCompletedAt(java.time.Instant.now());
            }
            return repository.save(entity);
        }
        return null;
    }
}
