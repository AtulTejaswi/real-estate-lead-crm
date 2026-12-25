package com.example.crm.phase7;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Service layer for RetentionJob (Phase 7). */
@Service
@Transactional
public class RetentionJobService {

    private final RetentionJobRepository repository;

    public RetentionJobService(RetentionJobRepository repository) {
        this.repository = repository;
    }

    public RetentionJob create(RetentionJob entity) {
        return repository.save(entity);
    }

    public Optional<RetentionJob> findById(UUID id) {
        return repository.findById(id);
    }

    public List<RetentionJob> findByOrganizationIdAndStatus(UUID organizationId, String status) {
        return repository.findByOrganizationIdAndStatus(organizationId, status);
    }

    public List<RetentionJob> findByTableName(String tableName) {
        return repository.findByTableName(tableName);
    }

    public RetentionJob updateStatus(UUID id, String newStatus) {
        Optional<RetentionJob> opt = repository.findById(id);
        if (opt.isPresent()) {
            RetentionJob entity = opt.get();
            entity.setStatus(newStatus);
            if (newStatus.equalsIgnoreCase("COMPLETED") || newStatus.equalsIgnoreCase("FAILED")) {
                entity.setCompletedAt(java.time.Instant.now());
            }
            return repository.save(entity);
        }
        return null;
    }
}
