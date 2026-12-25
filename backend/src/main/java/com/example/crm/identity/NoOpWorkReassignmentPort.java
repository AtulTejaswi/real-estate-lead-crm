package com.example.crm.identity;

import java.util.UUID;

/** Phase 2 fallback adapter. The JDBC adapter is primary once the lead tables exist. */
public class NoOpWorkReassignmentPort implements WorkReassignmentPort {

    @Override
    public long countOpenWork(UUID orgId, UUID userId) {
        return 0;
    }

    @Override
    public void reassignOpenWork(UUID orgId, UUID fromUserId, UUID toUserId) {
        // No-op until leads and tasks arrive.
    }
}
