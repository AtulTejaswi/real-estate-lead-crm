package com.example.crm.identity;

import java.util.UUID;
import org.springframework.stereotype.Component;

/** Phase 2 adapter: there is no lead or task table yet, so no open work exists to reassign. */
@Component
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
