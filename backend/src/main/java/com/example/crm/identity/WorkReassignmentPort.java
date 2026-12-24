package com.example.crm.identity;

import java.util.UUID;

/**
 * Port for reassigning open work when a user is deactivated. Phase 2 has no lead or task tables
 * yet, so the default adapter is a no-op; later phases replace it. Calls run in the caller's
 * transaction.
 */
public interface WorkReassignmentPort {

    long countOpenWork(UUID orgId, UUID userId);

    void reassignOpenWork(UUID orgId, UUID fromUserId, UUID toUserId);
}
