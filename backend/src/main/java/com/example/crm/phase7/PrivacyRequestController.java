package com.example.crm.phase7;

import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phase7/privacy-requests")
public class PrivacyRequestController {

    private final PrivacyRequestService service;

    public PrivacyRequestController(PrivacyRequestService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<PrivacyRequest> create(@RequestBody PrivacyRequest entity) {
        return ResponseEntity.ok(service.create(entity));
    }

    @GetMapping("/{id}")
    public ResponseEntity<PrivacyRequest> getById(@PathVariable UUID id) {
        return service.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/org/{orgId}/status/{status}")
    public ResponseEntity<List<PrivacyRequest>> findByOrgAndStatus(
            @PathVariable UUID orgId, @PathVariable String status) {
        return ResponseEntity.ok(service.findByOrganizationIdAndStatus(orgId, status));
    }

    @GetMapping("/subject/{subjectId}/type/{subjectType}")
    public ResponseEntity<PrivacyRequest> findBySubject(
            @PathVariable UUID subjectId, @PathVariable String subjectType) {
        return ResponseEntity.ok(service.findBySubjectIdAndType(subjectId, subjectType));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<PrivacyRequest> updateStatus(@PathVariable UUID id, @RequestParam String newStatus) {
        PrivacyRequest updated = service.updateStatus(id, newStatus);
        if (updated == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(updated);
    }
}
