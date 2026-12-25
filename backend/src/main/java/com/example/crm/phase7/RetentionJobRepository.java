package com.example.crm.phase7;

import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/** Spring Data JPA repository for RetentionJob. */
@Repository
public interface RetentionJobRepository extends JpaRepository<RetentionJob, UUID> {

    /** Find pending retention jobs for an organization. */
    java.util.List<RetentionJob> findByOrganizationIdAndStatus(UUID organizationId, String status);

    /** Find retention jobs by table name. */
    java.util.List<RetentionJob> findByTableName(String tableName);
}
