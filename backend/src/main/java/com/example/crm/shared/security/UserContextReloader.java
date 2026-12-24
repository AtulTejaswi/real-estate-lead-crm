package com.example.crm.shared.security;

import java.util.UUID;

public interface UserContextReloader {
    void reloadUserContext(UUID userId, UUID orgId, int tokenVersion, UUID sessionId);
}
