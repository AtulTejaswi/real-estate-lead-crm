package com.example.crm.phase7;

import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phase7/export-jobs")
public class ExportJobController {

    private final ExportJobService service;

    public ExportJobController(ExportJobService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<ExportJob> create(@RequestBody ExportJob entity) {
        return ResponseEntity.ok(service.create(entity));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ExportJob> getById(@PathVariable UUID id) {
        return service.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/org/{orgId}/status/{status}")
    public ResponseEntity<List<ExportJob>> findByOrgAndStatus(@PathVariable UUID orgId, @PathVariable String status) {
        return ResponseEntity.ok(service.findByOrganizationIdAndStatus(orgId, status));
    }

    @GetMapping("/lead/{leadId}")
    public ResponseEntity<ExportJob> findByLead(@PathVariable UUID leadId) {
        return ResponseEntity.ok(service.findByLeadId(leadId));
    }

    @PatchMapping("/{id}/status")
    public ResponseEntity<ExportJob> updateStatus(@PathVariable UUID id, @RequestParam String newStatus) {
        ExportJob updated = service.updateStatus(id, newStatus);
        if (updated == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(updated);
    }
}
