package com.example.crm.shared.security;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.UUID;
import javax.crypto.SecretKey;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import org.springframework.security.oauth2.jwt.JwtTimestampValidator;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import org.springframework.stereotype.Service;

@Service
public class JwtService {

    private final SecretKey secretKey;
    private final long accessTtlMinutes;
    private final JwtEncoder encoder;
    private final JwtDecoder decoder;

    public JwtService(
            @Value("${crm.auth.jwt-secret}") String jwtSecret,
            @Value("${crm.auth.access-token-ttl-minutes:10}") long accessTtlMinutes) {
        this.secretKey = new javax.crypto.spec.SecretKeySpec(
                jwtSecret.getBytes(java.nio.charset.StandardCharsets.UTF_8), "HmacSHA256");
        this.accessTtlMinutes = accessTtlMinutes;
        MacAlgorithm alg = MacAlgorithm.HS256;
        this.encoder = NimbusJwtEncoder.withSecretKey(secretKey).build();
        NimbusJwtDecoder jwtDecoder =
                NimbusJwtDecoder.withSecretKey(secretKey).macAlgorithm(alg).build();
        jwtDecoder.setJwtValidator(new org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator<>(
                new JwtTimestampValidator(java.time.Duration.ofSeconds(60)),
                new org.springframework.security.oauth2.jwt.JwtIssuerValidator("crm-api")));
        this.decoder = jwtDecoder;
    }

    public String generateAccessToken(UUID userId, UUID orgId, String role, int tokenVersion, UUID sessionId) {
        return generateAccessToken(userId, orgId, role, tokenVersion, sessionId, false);
    }

    public String generateAccessToken(
            UUID userId, UUID orgId, String role, int tokenVersion, UUID sessionId, boolean restricted) {
        Instant now = Instant.now();
        JwtClaimsSet.Builder builder = JwtClaimsSet.builder()
                .subject(userId.toString())
                .issuer("crm-api")
                .issuedAt(now)
                .expiresAt(now.plus(accessTtlMinutes, ChronoUnit.MINUTES))
                .claim("org", orgId.toString())
                .claim("role", role)
                .claim("ver", tokenVersion)
                .claim("sid", sessionId.toString())
                .claim("typ", "access");
        if (restricted) {
            builder.claim("restricted", true);
        }
        return encoder.encode(JwtEncoderParameters.from(builder.build())).getTokenValue();
    }

    public boolean isRestricted(org.springframework.security.oauth2.jwt.Jwt jwt) {
        return Boolean.TRUE.equals(jwt.getClaim("restricted"));
    }

    public String getChallengeId(org.springframework.security.oauth2.jwt.Jwt jwt) {
        return jwt.getClaimAsString("jti");
    }

    public String generateMfaChallengeToken(UUID userId, UUID orgId, UUID challengeId) {
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(userId.toString())
                .issuer("crm-api")
                .issuedAt(now)
                .expiresAt(now.plus(5, ChronoUnit.MINUTES))
                .claim("org", orgId.toString())
                .claim("jti", challengeId.toString())
                .claim("typ", "mfa")
                .build();
        return encoder.encode(JwtEncoderParameters.from(claims)).getTokenValue();
    }

    /** Short-lived token that lets the client pick one workspace after the password was validated. */
    public String generateWorkspaceChallengeToken(String email, UUID challengeId) {
        Instant now = Instant.now();
        JwtClaimsSet claims = JwtClaimsSet.builder()
                .subject(email)
                .issuer("crm-api")
                .issuedAt(now)
                .expiresAt(now.plus(5, ChronoUnit.MINUTES))
                .claim("jti", challengeId.toString())
                .claim("typ", "workspace")
                .build();
        return encoder.encode(JwtEncoderParameters.from(claims)).getTokenValue();
    }

    public org.springframework.security.oauth2.jwt.Jwt decodeToken(String token) {
        return decoder.decode(token);
    }

    public UUID getUserId(org.springframework.security.oauth2.jwt.Jwt jwt) {
        return UUID.fromString(jwt.getSubject());
    }

    public UUID extractUserId(String token) {
        org.springframework.security.oauth2.jwt.Jwt jwt = decodeToken(token);
        return getUserId(jwt);
    }

    public UUID getOrgId(org.springframework.security.oauth2.jwt.Jwt jwt) {
        String org = jwt.getClaimAsString("org");
        return org != null ? UUID.fromString(org) : null;
    }

    public String getRole(org.springframework.security.oauth2.jwt.Jwt jwt) {
        return jwt.getClaimAsString("role");
    }

    public int getTokenVersion(org.springframework.security.oauth2.jwt.Jwt jwt) {
        Object ver = jwt.getClaim("ver");
        return ver != null ? ((Number) ver).intValue() : 0;
    }

    public UUID getSessionId(org.springframework.security.oauth2.jwt.Jwt jwt) {
        String sid = jwt.getClaimAsString("sid");
        return sid != null ? UUID.fromString(sid) : null;
    }

    public String getTokenType(org.springframework.security.oauth2.jwt.Jwt jwt) {
        return jwt.getClaimAsString("typ");
    }

    public String generateCsrfToken(String refreshToken) {
        try {
            javax.crypto.Mac mac = javax.crypto.Mac.getInstance("HmacSHA256");
            mac.init(new javax.crypto.spec.SecretKeySpec(secretKey.getEncoded(), "HmacSHA256"));
            byte[] hash = mac.doFinal(("csrf:" + refreshToken).getBytes(java.nio.charset.StandardCharsets.UTF_8));
            return bytesToHex(hash);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private static String bytesToHex(byte[] bytes) {
        StringBuilder sb = new StringBuilder();
        for (byte b : bytes) {
            sb.append(String.format("%02x", b));
        }
        return sb.toString();
    }
}
