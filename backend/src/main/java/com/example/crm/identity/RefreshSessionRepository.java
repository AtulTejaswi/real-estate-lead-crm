package com.example.crm.identity;

import java.time.Instant;
import java.util.UUID;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class RefreshSessionRepository {

    private final JdbcTemplate jdbc;

    public RefreshSessionRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public RefreshSession findByTokenHash(String tokenHash) {
        String sql =
                "SELECT id, organization_id, user_id, family_id, device_name, user_agent, ip, created_at, last_used_at, expires_at, rotated_at, revoked_at, replaced_by_id FROM refresh_session WHERE token_hash = ?";
        return jdbc.queryForObject(
                sql,
                (rs, rowNum) -> {
                    RefreshSession session = new RefreshSession();
                    session.setId(rs.getObject("id", UUID.class));
                    session.setOrganizationId(rs.getObject("organization_id", UUID.class));
                    session.setUserId(rs.getObject("user_id", UUID.class));
                    session.setFamilyId(rs.getObject("family_id", UUID.class));
                    session.setDeviceName(rs.getString("device_name"));
                    session.setUserAgent(rs.getString("user_agent"));
                    session.setIp(rs.getString("ip"));
                    session.setCreatedAt(
                            rs.getTimestamp("created_at") != null
                                    ? rs.getTimestamp("created_at").toInstant()
                                    : null);
                    session.setLastUsedAt(
                            rs.getTimestamp("last_used_at") != null
                                    ? rs.getTimestamp("last_used_at").toInstant()
                                    : null);
                    session.setExpiresAt(
                            rs.getTimestamp("expires_at") != null
                                    ? rs.getTimestamp("expires_at").toInstant()
                                    : null);
                    session.setRotatedAt(
                            rs.getTimestamp("rotated_at") != null
                                    ? rs.getTimestamp("rotated_at").toInstant()
                                    : null);
                    session.setRevokedAt(
                            rs.getTimestamp("revoked_at") != null
                                    ? rs.getTimestamp("revoked_at").toInstant()
                                    : null);
                    session.setReplacedById(rs.getObject("replaced_by_id", UUID.class));
                    return session;
                },
                tokenHash);
    }

    public RefreshSession save(RefreshSession session) {
        String sql =
                "INSERT INTO refresh_session (id, organization_id, user_id, family_id, device_name, user_agent, ip, created_at, last_used_at, expires_at, rotated_at, revoked_at, replaced_by_id, token_hash) "
                        + "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        String tokenHash = generateTokenHash();
        jdbc.update(
                sql,
                session.getId(),
                session.getOrganizationId(),
                session.getUserId(),
                session.getFamilyId(),
                session.getDeviceName(),
                session.getUserAgent(),
                session.getIp(),
                java.sql.Timestamp.from(Instant.now()),
                java.sql.Timestamp.from(Instant.now()),
                java.sql.Timestamp.from(session.getExpiresAt()),
                toTimestamp(session.getRotatedAt()),
                toTimestamp(session.getRevokedAt()),
                session.getReplacedById(),
                tokenHash);
        session.setTokenHash(tokenHash);
        return session;
    }

    private static java.sql.Timestamp toTimestamp(Instant instant) {
        return instant == null ? null : java.sql.Timestamp.from(instant);
    }

    public void saveTokenHash(UUID sessionId, String tokenHash) {
        String sql = "UPDATE refresh_session SET token_hash = ? WHERE id = ?";
        jdbc.update(sql, tokenHash, sessionId);
    }

    public void revoke(UUID sessionId) {
        String sql = "UPDATE refresh_session SET revoked_at = COALESCE(revoked_at, NOW()) WHERE id = ?";
        jdbc.update(sql, sessionId);
    }

    public void revokeFamily(UUID familyId, UUID excludeSessionId) {
        String sql =
                "UPDATE refresh_session SET revoked_at = NOW(), replaced_by_id = ? WHERE family_id = ? AND id <> ?";
        jdbc.update(sql, excludeSessionId, familyId, excludeSessionId);
    }

    public void revokeAllByUser(UUID userId) {
        String sql = "UPDATE refresh_session SET revoked_at = NOW() WHERE user_id = ?";
        jdbc.update(sql, userId);
    }

    public void revokeAllByUserExcept(UUID userId, UUID excludeSessionId) {
        if (excludeSessionId == null) {
            revokeAllByUser(userId);
            return;
        }
        String sql =
                "UPDATE refresh_session SET revoked_at = NOW() WHERE user_id = ? AND id <> ? AND revoked_at IS NULL";
        jdbc.update(sql, userId, excludeSessionId);
    }

    public String generateTokenHash() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return bytesToHex(bytes);
    }

    public String generateRefreshTokenValue() {
        byte[] bytes = new byte[32];
        new java.security.SecureRandom().nextBytes(bytes);
        return bytesToHex(bytes);
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }
}
