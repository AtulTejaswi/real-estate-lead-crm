package com.example.crm.phase7;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Service layer for ReportDef (Phase 7). */
@Service
@Transactional
public class ReportDefService {

    private final ReportDefRepository repository;

    public ReportDefService(ReportDefRepository repository) {
        this.repository = repository;
    }

    public ReportDef create(ReportDef entity) {
        return repository.save(entity);
    }

    public Optional<ReportDef> findById(UUID id) {
        return repository.findById(id);
    }

    public List<ReportDef> findByOrganizationIdAndIsPublic(UUID organizationId, boolean isPublic) {
        return repository.findByOrganizationIdAndIsPublic(organizationId, isPublic);
    }

    public ReportDef findByNameAndOrganizationId(String name, UUID organizationId) {
        return repository.findByNameAndOrganizationId(name, organizationId);
    }

    public ReportDef updatePublicStatus(UUID id, boolean isPublic) {
        Optional<ReportDef> opt = repository.findById(id);
        if (opt.isPresent()) {
            ReportDef entity = opt.get();
            entity.setPublic(isPublic);
            return repository.save(entity);
        }
        return null;
    }
}
