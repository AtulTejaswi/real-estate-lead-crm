package com.example.crm.identity;

import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Locale;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;

/**
 * AUTH-06 throttling. Counters are keyed by SHA-256 of the account key (organisation slug +
 * email) and of the client IP; raw identifiers never reach the table. The lockout is temporary:
 * 5 failures lock for 30 seconds, each further failure doubles the lock up to a 15-minute cap,
 * and the counter resets after 60 quiet minutes.
 */
@Service
public class AuthThrottleService {

    private final JdbcTemplate jdbc;
    private final int maxFailures;
    private final long baseSeconds;
    private final long maxSeconds;
    private final long quietSeconds;
    private final Clock clock;

    public AuthThrottleService(
            JdbcTemplate jdbc,
            @Value("${crm.auth.lockout.max-failures:5}") int maxFailures,
            @Value("${crm.auth.lockout.base-seconds:30}") long baseSeconds,
            @Value("${crm.auth.lockout.max-seconds:900}") long maxSeconds,
            @Value("${crm.auth.lockout.quiet-minutes:60}") long quietMinutes,
            Clock clock) {
        this.jdbc = jdbc;
        this.maxFailures = maxFailures;
        this.baseSeconds = baseSeconds;
        this.maxSeconds = maxSeconds;
        this.quietSeconds = quietMinutes * 60;
        this.clock = clock;
    }

    private record Row(int failureCount, Instant lockedUntil, Instant updatedAt) {}

    public static String accountKey(String organizationSlug, String email) {
        String slug = organizationSlug == null ? "" : organizationSlug.strip().toLowerCase(Locale.ROOT);
        String cleanEmail = email == null ? "" : email.strip().toLowerCase(Locale.ROOT);
        return sha256("account:" + slug + ":" + cleanEmail);
    }

    public static String ipKey(String ip) {
        String cleanIp = ip == null || ip.isBlank() ? "unknown" : ip.strip();
        return sha256("ip:" + cleanIp);
    }

    public void checkNotLocked(String accountKey, String ipKey) {
        Instant now = clock.instant();
        List<Instant> locks = jdbc.query(
                "SELECT locked_until FROM auth_throttle"
                        + " WHERE key_hash IN (?, ?) AND locked_until IS NOT NULL AND locked_until > ?",
                (rs, rowNum) -> rs.getTimestamp("locked_until").toInstant(),
                accountKey,
                ipKey,
                java.sql.Timestamp.from(now));
        if (!locks.isEmpty()) {
            throw new ApiException(
                    HttpStatus.TOO_MANY_REQUESTS, "TOO_MANY_ATTEMPTS", "Too many sign-in attempts. Try again later.");
        }
    }

    public void recordFailure(String accountKey, String ipKey) {
        recordScopeFailure("ACCOUNT", accountKey);
        recordScopeFailure("IP", ipKey);
    }

    public void recordSuccess(String accountKey) {
        jdbc.update("DELETE FROM auth_throttle WHERE scope = 'ACCOUNT' AND key_hash = ?", accountKey);
    }

    private void recordScopeFailure(String scope, String keyHash) {
        Instant now = clock.instant();
        List<Row> rows = jdbc.query(
                "SELECT failure_count, locked_until, updated_at FROM auth_throttle"
                        + " WHERE scope = ? AND key_hash = ? FOR UPDATE",
                (rs, rowNum) -> new Row(
                        rs.getInt("failure_count"),
                        rs.getTimestamp("locked_until") != null
                                ? rs.getTimestamp("locked_until").toInstant()
                                : null,
                        rs.getTimestamp("updated_at").toInstant()),
                scope,
                keyHash);
        if (rows.isEmpty()) {
            jdbc.update(
                    "INSERT INTO auth_throttle (scope, key_hash, failure_count, locked_until,"
                            + " window_started_at, updated_at) VALUES (?, ?, 1, NULL, ?, ?)",
                    scope,
                    keyHash,
                    java.sql.Timestamp.from(now),
                    java.sql.Timestamp.from(now));
            return;
        }
        Row row = rows.get(0);
        boolean quiet = row.updatedAt().plusSeconds(quietSeconds).isBefore(now);
        int failures = quiet ? 1 : row.failureCount() + 1;
        Instant lockedUntil = null;
        if (failures >= maxFailures) {
            int exponent = Math.min(failures - maxFailures, 30);
            long duration = Math.min(baseSeconds * (1L << exponent), maxSeconds);
            lockedUntil = now.plusSeconds(duration);
        }
        jdbc.update(
                "UPDATE auth_throttle SET failure_count = ?, locked_until = ?,"
                        + " window_started_at = CASE WHEN ? THEN ? ELSE window_started_at END, updated_at = ?"
                        + " WHERE scope = ? AND key_hash = ?",
                failures,
                lockedUntil == null ? null : java.sql.Timestamp.from(lockedUntil),
                quiet,
                java.sql.Timestamp.from(now),
                java.sql.Timestamp.from(now),
                scope,
                keyHash);
    }

    private static String sha256(String value) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] hash = md.digest(value.getBytes(StandardCharsets.UTF_8));
            StringBuilder out = new StringBuilder();
            for (byte b : hash) {
                out.append(String.format("%02x", b));
            }
            return out.toString();
        } catch (Exception e) {
            throw new IllegalStateException("SHA-256 is not available.", e);
        }
    }
}
