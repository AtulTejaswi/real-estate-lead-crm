package com.example.crm.phase7;

import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phase7/retention-jobs")
public class RetentionJobController {

    private final RetentionJobService service;

    public RetentionJobController(RetentionJobService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<RetentionJob> create(@RequestBody RetentionJob entity) {
        return ResponseEntity.ok(service.create(entity));
    }

    @GetMapping("/{id}")
    public ResponseEntity<RetentionJob> getById(@PathVariable UUID id) {
        return service.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/org/{orgId}/status/{status}")
    public ResponseEntity<List<RetentionJob>> findByOrgAndStatus(
            @PathVariable UUID orgId, @PathVariable String status) {
        return ResponseEntity.ok(service.findByOrganizationIdAndStatus(orgId, status));
    }

    @GetMapping("/table/{tableName}")
    public ResponseEntity<List<RetentionJob>> findByTableName(@PathVariable String tableName) {
        return ResponseEntity.ok(service.findByTableName(tableName));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<RetentionJob> updateStatus(@PathVariable UUID id, @RequestParam String newStatus) {
        RetentionJob updated = service.updateStatus(id, newStatus);
        if (updated == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(updated);
    }
}
