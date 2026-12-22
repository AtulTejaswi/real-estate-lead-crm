package com.example.crm.identity;

import java.util.UUID;

/** Ids created by the first-admin command. */
public record BootstrapResult(UUID organizationId, UUID adminUserId, String organizationSlug, String traceId) {}
