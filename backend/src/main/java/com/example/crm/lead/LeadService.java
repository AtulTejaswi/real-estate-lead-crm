package com.example.crm.lead;

import com.example.crm.shared.web.ApiException;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class LeadService {

    private final JdbcTemplate jdbc;

    public LeadService(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public record LeadView(UUID id, String leadNumber, String name) {}

    @Transactional(readOnly = true)
    public List<LeadView> listLeads(UUID orgId, UUID userId) {
        setTenant(orgId);
        return jdbc.query(
                "SELECT id, lead_number, name FROM lead WHERE organization_id = ? ORDER BY created_at DESC",
                (rs, rowNum) ->
                        new LeadView(rs.getObject("id", UUID.class), rs.getString("lead_number"), rs.getString("name")),
                orgId);
    }

    @Transactional
    public LeadView createLead(UUID orgId, UUID userId, String name) {
        if (name == null || name.isBlank()) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name is required.");
        }
        setTenant(orgId);
        UUID id = UUID.randomUUID();
        String number = "L-" + Math.floorMod(id.hashCode(), 100000);
        jdbc.update(
                "INSERT INTO lead (id, organization_id, lead_number, name, created_by, updated_by) VALUES (?,?,?,?,?,?)",
                id,
                orgId,
                number,
                name.strip(),
                userId,
                userId);
        return new LeadView(id, number, name.strip());
    }

    private void setTenant(UUID orgId) {
        jdbc.queryForObject("SELECT set_config('app.organization_id', ?, true)", String.class, orgId.toString());
    }
}
