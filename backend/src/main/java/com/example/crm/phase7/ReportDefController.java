package com.example.crm.phase7;

import java.util.List;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/phase7/report-defs")
public class ReportDefController {

    private final ReportDefService service;

    public ReportDefController(ReportDefService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<ReportDef> create(@RequestBody ReportDef entity) {
        return ResponseEntity.ok(service.create(entity));
    }

    @GetMapping("/{id}")
    public ResponseEntity<ReportDef> getById(@PathVariable UUID id) {
        return service.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @GetMapping("/org/{orgId}/public/{isPublic}")
    public ResponseEntity<List<ReportDef>> findByOrgAndPublic(
            @PathVariable UUID orgId, @PathVariable boolean isPublic) {
        return ResponseEntity.ok(service.findByOrganizationIdAndIsPublic(orgId, isPublic));
    }

    @GetMapping("/name/{name}/org/{orgId}")
    public ResponseEntity<ReportDef> findByNameAndOrg(@PathVariable String name, @PathVariable UUID orgId) {
        return ResponseEntity.ok(service.findByNameAndOrganizationId(name, orgId));
    }

    @PatchMapping("/{id}/public")
    public ResponseEntity<ReportDef> updatePublic(@PathVariable UUID id, @RequestParam boolean isPublic) {
        ReportDef updated = service.updatePublicStatus(id, isPublic);
        if (updated == null) {
            return ResponseEntity.notFound().build();
        }
        return ResponseEntity.ok(updated);
    }
}
