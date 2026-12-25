package com.example.crm.phase7;

import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/** Spring Data JPA repository for ReportDef. */
@Repository
public interface ReportDefRepository extends JpaRepository<ReportDef, UUID> {

    /** Find public report definitions for an organization. */
    java.util.List<ReportDef> findByOrganizationIdAndIsPublic(UUID organizationId, boolean isPublic);

    /** Find report definition by name and organization. */
    ReportDef findByNameAndOrganizationId(String name, UUID organizationId);
}
