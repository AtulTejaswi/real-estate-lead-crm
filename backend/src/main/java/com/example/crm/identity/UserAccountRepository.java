package com.example.crm.identity;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Repository;

@Repository
public class UserAccountRepository {

    private final JdbcTemplate jdbc;

    public UserAccountRepository(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    public AuthService.UserContext findByEmail(String email) {
        String sql =
                "SELECT id, organization_id, email, password_hash, status, mfa_required, token_version FROM user_account WHERE email = ?";
        return jdbc.queryForObject(
                sql,
                (rs, rowNum) -> {
                    java.util.UUID id = rs.getObject("id", java.util.UUID.class);
                    java.util.UUID orgId = rs.getObject("organization_id", java.util.UUID.class);
                    String dbEmail = rs.getString("email");
                    String pwHash = rs.getString("password_hash");
                    String status = rs.getString("status");
                    boolean mfaRequired = rs.getBoolean("mfa_required");
                    int tokenVersion = rs.getInt("token_version");
                    return new AuthService.UserContext(id, orgId, dbEmail, pwHash, status, mfaRequired, tokenVersion);
                },
                email);
    }

    public int getTokenVersion(java.util.UUID userId) {
        String sql = "SELECT token_version FROM user_account WHERE id = ?";
        return jdbc.queryForObject(sql, Integer.class, userId);
    }

    public void updateTokenVersion(java.util.UUID userId, int newVersion) {
        String sql = "UPDATE user_account SET token_version = ? WHERE id = ?";
        jdbc.update(sql, newVersion, userId);
    }
}
