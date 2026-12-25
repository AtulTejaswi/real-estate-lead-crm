package com.example.crm.phase7;

import com.example.crm.shared.id.Uuids;
import jakarta.persistence.*;
import jakarta.persistence.Entity;
import jakarta.persistence.PrePersist;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** Entity representing a privacy request (GDPR/CCPA) (Phase 7). */
@Entity
@Table(name = "privacy_request")
public class PrivacyRequest {

    @Id
    @Column(name = "id", columnDefinition = "uuid")
    private UUID id;

    @Column(name = "organization_id", nullable = false, columnDefinition = "uuid")
    private UUID organizationId;

    @Column(name = "request_type", nullable = false, length = 30)
    private String requestType; // ACCESS, DELETE, EXPORT

    @Column(name = "subject_type", nullable = false, length = 20)
    private String subjectType; // LEAD, ORGANIZATION, CONTACT

    @Column(name = "subject_id", nullable = false, columnDefinition = "uuid")
    private UUID subjectId;

    @Column(name = "status", nullable = false, length = 20)
    private String status; // PENDING, IN_PROGRESS, COMPLETED, REJECTED

    @Column(name = "requested_at")
    private Instant requestedAt;

    @Column(name = "resolved_at")
    private Instant resolvedAt;

    @Column(name = "resolved_by", columnDefinition = "uuid")
    private UUID resolvedBy;

    @Column(name = "request_data", columnDefinition = "jsonb")
    private String requestData; // free‑form JSON

    @Column(name = "created_at")
    private Instant createdAt;

    @Column(name = "created_by", nullable = false, columnDefinition = "uuid")
    private UUID createdBy;

    /** Default constructor – JPA requires a no‑arg constructor. */
    public PrivacyRequest() {}

    public PrivacyRequest(
            UUID organizationId,
            String requestType,
            String subjectType,
            UUID subjectId,
            String status,
            UUID createdBy) {
        this.organizationId = organizationId;
        this.requestType = requestType;
        this.subjectType = subjectType;
        this.subjectId = subjectId;
        this.status = status;
        this.createdBy = createdBy;
        this.requestedAt = Instant.now();
        this.createdAt = Instant.now();
    }

    @PrePersist
    protected void onCreate() {
        if (id == null) {
            id = Uuids.v7();
        }
        if (status == null) {
            status = "PENDING";
        }
        if (requestedAt == null) {
            requestedAt = Instant.now();
        }
        if (createdAt == null) {
            createdAt = Instant.now();
        }
    }

    // --- getters and setters ---------------------------------------------------

    public UUID getId() {
        return id;
    }

    public void setId(UUID id) {
        this.id = id;
    }

    public UUID getOrganizationId() {
        return organizationId;
    }

    public void setOrganizationId(UUID organizationId) {
        this.organizationId = organizationId;
    }

    public String getRequestType() {
        return requestType;
    }

    public void setRequestType(String requestType) {
        this.requestType = requestType;
    }

    public String getSubjectType() {
        return subjectType;
    }

    public void setSubjectType(String subjectType) {
        this.subjectType = subjectType;
    }

    public UUID getSubjectId() {
        return subjectId;
    }

    public void setSubjectId(UUID subjectId) {
        this.subjectId = subjectId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Instant getRequestedAt() {
        return requestedAt;
    }

    public void setRequestedAt(Instant requestedAt) {
        this.requestedAt = requestedAt;
    }

    public Instant getResolvedAt() {
        return resolvedAt;
    }

    public void setResolvedAt(Instant resolvedAt) {
        this.resolvedAt = resolvedAt;
    }

    public UUID getResolvedBy() {
        return resolvedBy;
    }

    public void setResolvedBy(UUID resolvedBy) {
        this.resolvedBy = resolvedBy;
    }

    public String getRequestData() {
        return requestData;
    }

    public void setRequestData(String requestData) {
        this.requestData = requestData;
    }

    public Instant getCreatedAt() {
        return createdAt;
    }

    public void setCreatedAt(Instant createdAt) {
        this.createdAt = createdAt;
    }

    public UUID getCreatedBy() {
        return createdBy;
    }

    public void setCreatedBy(UUID createdBy) {
        this.createdBy = createdBy;
    }
}
