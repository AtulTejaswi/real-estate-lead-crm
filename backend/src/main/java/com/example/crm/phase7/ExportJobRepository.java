package com.example.crm.phase7;

import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/** Spring Data JPA repository for ExportJob. */
@Repository
public interface ExportJobRepository extends JpaRepository<ExportJob, UUID> {

    /** Find pending export jobs for a given organization. */
    java.util.List<ExportJob> findByOrganizationIdAndStatus(UUID organizationId, String status);

    /** Find export job by lead id. */
    ExportJob findByLeadId(UUID leadId);
}
