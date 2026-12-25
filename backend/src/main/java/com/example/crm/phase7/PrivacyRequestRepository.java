package com.example.crm.phase7;

import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

/** Spring Data JPA repository for PrivacyRequest. */
@Repository
public interface PrivacyRequestRepository extends JpaRepository<PrivacyRequest, UUID> {

    /** Find pending privacy requests for an organization. */
    java.util.List<PrivacyRequest> findByOrganizationIdAndStatus(UUID organizationId, String status);

    /** Find privacy request by subject. */
    PrivacyRequest findBySubjectIdAndSubjectType(UUID subjectId, String subjectType);
}
