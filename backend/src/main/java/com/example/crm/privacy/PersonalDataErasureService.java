package com.example.crm.privacy;

import com.example.crm.file.ObjectStorage;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * SET-04, SET-05: erases or restricts a person's data. Erasure removes matched leads and their
 * timeline, stage and assignment history (database cascades), removes the stored file bytes and
 * metadata of their attachments, and unlinks merged duplicates first. Audit rows stay because the
 * audit log is append-only and contains no contact details.
 */
@Service
public class PersonalDataErasureService {

    private static final int CHUNK = 200;

    private final JdbcTemplate jdbc;
    private final ObjectStorage storage;

    public PersonalDataErasureService(JdbcTemplate jdbc, ObjectStorage storage) {
        this.jdbc = jdbc;
        this.storage = storage;
    }

    /** Erases every lead of the organisation that matches the phone and/or email. */
    public int eraseMatchingLeads(UUID orgId, String phone, String email) {
        List<UUID> ids = findMatchingLeadIds(orgId, phone, email);
        return ids.isEmpty() ? 0 : eraseLeads(orgId, ids);
    }

    /** Marks every matching lead as do-not-contact and records the consent withdrawal. */
    public int markDoNotContact(UUID orgId, String phone, String email) {
        List<UUID> ids = findMatchingLeadIds(orgId, phone, email);
        int updated = 0;
        for (UUID id : ids) {
            updated += jdbc.update(
                    "UPDATE lead SET do_not_contact = true, consent_status = 'WITHDRAWN', "
                            + "consent_recorded_at = now(), version = version + 1, updated_at = now() "
                            + "WHERE organization_id = ? AND id = ?",
                    orgId,
                    id);
        }
        return updated;
    }

    /** Deletes the given leads with all history and files. Returns the number of leads deleted. */
    public int eraseLeads(UUID orgId, List<UUID> leadIds) {
        if (leadIds.isEmpty()) {
            return 0;
        }
        for (int i = 0; i < leadIds.size(); i += CHUNK) {
            List<UUID> chunk = leadIds.subList(i, Math.min(i + CHUNK, leadIds.size()));
            List<Object> args = withIds(orgId, chunk);
            String placeholders = placeholders(chunk.size());
            List<String> keys = jdbc.query(
                    "SELECT storage_key FROM attachment WHERE organization_id = ? AND parent_type = 'LEAD' "
                            + "AND parent_id IN (" + placeholders + ")",
                    (rs, rowNum) -> rs.getString(1),
                    args.toArray());
            for (String key : keys) {
                try {
                    storage.delete(key);
                } catch (RuntimeException e) {
                    // A missing object is already erased; the metadata row is removed below.
                }
            }
            jdbc.update(
                    "DELETE FROM attachment WHERE organization_id = ? AND parent_type = 'LEAD' " + "AND parent_id IN ("
                            + placeholders + ")",
                    args.toArray());
        }
        // Remove references from merged duplicates before deleting, so the foreign key allows it.
        for (int i = 0; i < leadIds.size(); i += CHUNK) {
            List<UUID> chunk = leadIds.subList(i, Math.min(i + CHUNK, leadIds.size()));
            List<Object> args = withIds(orgId, chunk);
            jdbc.update(
                    "UPDATE lead SET merged_into_lead_id = NULL, merged_at = NULL "
                            + "WHERE organization_id = ? AND merged_into_lead_id IN (" + placeholders(chunk.size())
                            + ")",
                    args.toArray());
        }
        int deleted = 0;
        for (int i = 0; i < leadIds.size(); i += CHUNK) {
            List<UUID> chunk = leadIds.subList(i, Math.min(i + CHUNK, leadIds.size()));
            List<Object> args = withIds(orgId, chunk);
            deleted += jdbc.update(
                    "DELETE FROM lead WHERE organization_id = ? AND id IN (" + placeholders(chunk.size()) + ")",
                    args.toArray());
        }
        return deleted;
    }

    private List<UUID> findMatchingLeadIds(UUID orgId, String phone, String email) {
        String e164 = normalizePhoneOrNull(phone);
        String rawPhone = phone == null || phone.isBlank() ? null : phone.strip();
        String safePhone = e164 != null ? e164 : rawPhone;
        String safeEmail =
                email == null || email.isBlank() ? null : email.strip().toLowerCase(Locale.ROOT);
        if (safePhone == null && safeEmail == null) {
            return List.of();
        }
        StringBuilder sql = new StringBuilder("SELECT id FROM lead WHERE organization_id = ? AND (");
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        boolean first = true;
        if (safePhone != null) {
            sql.append("phone_e164 = ? OR alternate_phone_e164 = ? OR phone_raw = ?");
            args.add(safePhone);
            args.add(safePhone);
            args.add(rawPhone);
            first = false;
        }
        if (safeEmail != null) {
            if (!first) {
                sql.append(" OR ");
            }
            sql.append("lower(email) = ?");
            args.add(safeEmail);
        }
        sql.append(") ORDER BY created_at");
        return jdbc.query(sql.toString(), (rs, rowNum) -> rs.getObject("id", UUID.class), args.toArray());
    }

    private static List<Object> withIds(UUID orgId, List<UUID> ids) {
        List<Object> args = new ArrayList<>();
        args.add(orgId);
        args.addAll(ids);
        return args;
    }

    private static String placeholders(int count) {
        return String.join(",", java.util.Collections.nCopies(count, "?"));
    }

    /** Same normalisation as LeadService: ten digits get +91, otherwise the digits keep a + prefix. */
    static String normalizePhoneOrNull(String raw) {
        if (raw == null || raw.isBlank()) {
            return null;
        }
        String trimmed = raw.strip();
        if (!trimmed.matches("^[0-9+\\s\\-().]+$")) {
            return null;
        }
        String digits = trimmed.replaceAll("[^0-9+]", "");
        if (digits.startsWith("+")) {
            return digits.matches("^\\+[1-9][0-9]{6,14}$") ? digits : null;
        }
        String onlyDigits = digits.replaceAll("[^0-9]", "");
        if (onlyDigits.length() == 10) {
            return "+91" + onlyDigits;
        }
        if (onlyDigits.length() == 12 && onlyDigits.startsWith("91")) {
            return "+" + onlyDigits;
        }
        if (onlyDigits.length() >= 7 && onlyDigits.length() <= 15) {
            return "+" + onlyDigits;
        }
        return null;
    }
}
