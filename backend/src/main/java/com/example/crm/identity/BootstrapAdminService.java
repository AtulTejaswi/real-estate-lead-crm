package com.example.crm.identity;

import com.example.crm.shared.audit.AuditEvent;
import com.example.crm.shared.audit.AuditEvent.ActorType;
import com.example.crm.shared.audit.AuditEventWriter;
import com.example.crm.shared.id.Uuids;
import java.time.ZoneId;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.UUID;
import java.util.regex.Pattern;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * AUTH-02 first-run bootstrap: creates the organisation and its first Admin in one transaction.
 * It refuses to run when an organisation already exists, so it is a one-time command and no
 * default account or password exists on a fresh install.
 *
 * <p>Run through the {@code bootstrap} Spring profile, which connects with the migration login
 * (the table owner). The runtime login ({@code crm_app}) has no INSERT grant on
 * {@code organization}.
 */
@Service
public class BootstrapAdminService {

    public static final String AUDIT_ACTION = "ADMIN_BOOTSTRAPPED";
    public static final String DEFAULT_TIMEZONE = "Asia/Kolkata";
    public static final String DEFAULT_CURRENCY = "INR";

    private static final Pattern SLUG = Pattern.compile("^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$");
    private static final Pattern EMAIL = Pattern.compile("^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$");
    private static final Pattern CURRENCY = Pattern.compile("^[A-Z]{3}$");

    private final JdbcTemplate jdbc;
    private final PasswordPolicy passwordPolicy;
    private final PasswordHasher passwordHasher;
    private final AuditEventWriter auditWriter;

    public BootstrapAdminService(
            JdbcTemplate jdbc,
            PasswordPolicy passwordPolicy,
            PasswordHasher passwordHasher,
            AuditEventWriter auditWriter) {
        this.jdbc = jdbc;
        this.passwordPolicy = passwordPolicy;
        this.passwordHasher = passwordHasher;
        this.auditWriter = auditWriter;
    }

    @Transactional
    public BootstrapResult bootstrap(BootstrapRequest request) {
        String organizationName = requireText(request.organizationName(), "Organisation name", 200);
        String organizationSlug = normalizeSlug(request.organizationSlug());
        String adminName = requireText(request.adminName(), "Admin name", 200);
        String adminEmail = normalizeEmail(request.adminEmail());
        String timezone = normalizeTimezone(request.timezone());
        String currency = normalizeCurrency(request.currency());
        requirePassword(request.password());

        // Serialise concurrent attempts and keep the one-time guarantee under a table lock.
        jdbc.execute("LOCK TABLE organization IN EXCLUSIVE MODE");
        Integer existing = jdbc.queryForObject("SELECT count(*) FROM organization", Integer.class);
        if (existing != null && existing > 0) {
            throw new BootstrapException(
                    "Bootstrap has already run: an organisation already exists. Use the password reset flow instead.");
        }
        List<UUID> adminRoles = jdbc.queryForList("SELECT id FROM role WHERE code = 'ADMIN'", UUID.class);
        if (adminRoles.size() != 1) {
            throw new IllegalStateException("ADMIN role seed is missing or duplicated; check migrations.");
        }

        UUID organizationId = Uuids.v7();
        UUID adminUserId = Uuids.v7();
        String traceId = "bootstrap-" + Uuids.v7();

        jdbc.update(
                "INSERT INTO organization (id, name, slug, timezone, currency) VALUES (?, ?, ?, ?, ?)",
                organizationId,
                organizationName,
                organizationSlug,
                timezone,
                currency);
        jdbc.update(
                "INSERT INTO user_account (id, organization_id, email, name, password_hash, status, mfa_required) "
                        + "VALUES (?, ?, ?, ?, ?, 'ACTIVE', false)",
                adminUserId,
                organizationId,
                adminEmail,
                adminName,
                passwordHasher.hash(request.password()));
        jdbc.update(
                "INSERT INTO user_role (organization_id, user_id, role_id) VALUES (?, ?, ?)",
                organizationId,
                adminUserId,
                adminRoles.getFirst());
        seedDefaults(organizationId, adminUserId);

        // Audit details must not contain contact details or secrets (plan 8.1).
        auditWriter.write(new AuditEvent(
                organizationId,
                null,
                ActorType.SYSTEM,
                AUDIT_ACTION,
                "organization",
                organizationId,
                null,
                null,
                traceId,
                Map.of("adminUserId", adminUserId.toString())));

        return new BootstrapResult(organizationId, adminUserId, organizationSlug, traceId);
    }

    /** PIPE-01: default stages and standard configuration lists for a new business. */
    private void seedDefaults(UUID organizationId, UUID adminUserId) {
        String[][] stages = {
            {"New", "OPEN"},
            {"Contacted", "OPEN"},
            {"Interested", "OPEN"},
            {"Follow-up Required", "OPEN"},
            {"Site Visit Scheduled", "OPEN"},
            {"Site Visit Completed", "OPEN"},
            {"Negotiation", "OPEN"},
            {"Converted", "WON"},
            {"Lost", "LOST"}
        };
        for (int i = 0; i < stages.length; i++) {
            jdbc.update(
                    "INSERT INTO pipeline_stage (id, organization_id, name, category, position, active, "
                            + "requires_lost_reason, created_by, updated_by) VALUES (?,?,?,?,?,true,?,?,?)",
                    Uuids.v7(),
                    organizationId,
                    stages[i][0],
                    stages[i][1],
                    i,
                    "LOST".equals(stages[i][1]),
                    adminUserId,
                    adminUserId);
        }
        String[] sources = {"Website", "Referral", "Walk-in", "Phone", "Social Media"};
        for (int i = 0; i < sources.length; i++) {
            jdbc.update(
                    "INSERT INTO lead_source (id, organization_id, name, sort_order, active, created_by, updated_by) "
                            + "VALUES (?,?,?,?,true,?,?)",
                    Uuids.v7(),
                    organizationId,
                    sources[i],
                    i,
                    adminUserId,
                    adminUserId);
        }
        String[] lostReasons = {"Budget mismatch", "Not ready yet", "Bought elsewhere", "No response", "Other"};
        for (int i = 0; i < lostReasons.length; i++) {
            jdbc.update(
                    "INSERT INTO lost_reason (id, organization_id, name, sort_order, active, created_by, updated_by) "
                            + "VALUES (?,?,?,?,true,?,?)",
                    Uuids.v7(),
                    organizationId,
                    lostReasons[i],
                    i,
                    adminUserId,
                    adminUserId);
        }
        String[] propertyTypes = {"Apartment", "Villa", "Independent House", "Plot", "Commercial"};
        for (int i = 0; i < propertyTypes.length; i++) {
            jdbc.update(
                    "INSERT INTO property_type (id, organization_id, name, sort_order, active, created_by, updated_by) "
                            + "VALUES (?,?,?,?,true,?,?)",
                    Uuids.v7(),
                    organizationId,
                    propertyTypes[i],
                    i,
                    adminUserId,
                    adminUserId);
        }
    }

    private void requirePassword(String password) {
        List<String> problems = passwordPolicy.violations(password);
        if (!problems.isEmpty()) {
            throw new BootstrapException("Password rejected: " + String.join(" ", problems));
        }
    }

    private static String requireText(String value, String label, int maxLength) {
        String text = value == null ? "" : value.strip();
        int length = text.codePointCount(0, text.length());
        if (text.isEmpty() || length > maxLength) {
            throw new BootstrapException(label + " must be 1 to " + maxLength + " characters long.");
        }
        if (text.codePoints().anyMatch(Character::isISOControl)) {
            throw new BootstrapException(label + " must not contain control characters.");
        }
        return text;
    }

    private static String normalizeSlug(String value) {
        String slug = value == null ? "" : value.strip().toLowerCase(Locale.ROOT);
        if (!SLUG.matcher(slug).matches()) {
            throw new BootstrapException(
                    "Organisation slug must be 3 to 64 characters: lowercase letters, digits and hyphens, "
                            + "starting and ending with a letter or digit.");
        }
        return slug;
    }

    private static String normalizeEmail(String value) {
        String email = value == null ? "" : value.strip().toLowerCase(Locale.ROOT);
        if (email.length() > 254 || !EMAIL.matcher(email).matches()) {
            throw new BootstrapException("Admin email is not a valid email address.");
        }
        return email;
    }

    private static String normalizeTimezone(String value) {
        String timezone = value == null || value.isBlank() ? DEFAULT_TIMEZONE : value.strip();
        if (!ZoneId.getAvailableZoneIds().contains(timezone)) {
            throw new BootstrapException("Unknown timezone '" + timezone + "'. Use an IANA name such as Asia/Kolkata.");
        }
        return timezone;
    }

    private static String normalizeCurrency(String value) {
        String currency = value == null || value.isBlank()
                ? DEFAULT_CURRENCY
                : value.strip().toUpperCase(Locale.ROOT);
        if (!CURRENCY.matcher(currency).matches()) {
            throw new BootstrapException("Currency must be a 3-letter ISO 4217 code such as INR.");
        }
        return currency;
    }
}
