package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.example.crm.shared.web.ApiException;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneId;
import java.time.ZoneOffset;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

/** S6 lockout tests: account/IP limits, backoff sequence, cap, automatic unlock and quiet reset. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.NONE)
@Testcontainers(disabledWithoutDocker = true)
class AuthThrottleTest {

    private static final String OWNER_PASSWORD = "crm_owner_test";

    @Container
    static PostgreSQLContainer<?> postgres =
            new PostgreSQLContainer<>(DockerImageName.parse("postgres:18")).withInitScript("db/test-roles.sql");

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "crm_app");
        registry.add("spring.datasource.password", () -> "crm_app_test");
        registry.add("spring.flyway.user", () -> "crm_owner");
        registry.add("spring.flyway.password", () -> OWNER_PASSWORD);
    }

    @Autowired
    JdbcTemplate jdbc;

    @BeforeEach
    void clearThrottle() {
        jdbc.update("DELETE FROM auth_throttle");
    }

    @Test
    void locksAtFiveFailuresDoublesToCapUnlocksAndResetsAfterQuietPeriod() {
        Instant t0 = Instant.parse("2026-12-24T10:00:00Z");
        MutableClock clock = new MutableClock(t0);
        AuthThrottleService service = new AuthThrottleService(jdbc, 5, 30, 900, 60, clock);
        String account = AuthThrottleService.accountKey("acme-realty", "Admin@Acme.test");
        assertThat(account).isEqualTo(AuthThrottleService.accountKey("ACME-REALTY", "admin@acme.test"));
        String ip = AuthThrottleService.ipKey("10.0.0.1");

        for (int i = 0; i < 4; i++) {
            service.recordFailure(account, ip);
            service.checkNotLocked(account, ip);
        }

        service.recordFailure(account, ip);
        assertThatThrownBy(() -> service.checkNotLocked(account, ip))
                .isInstanceOf(ApiException.class)
                .satisfies(e -> {
                    ApiException ex = (ApiException) e;
                    assertThat(ex.getStatus().value()).isEqualTo(429);
                    assertThat(ex.getCode()).isEqualTo("TOO_MANY_ATTEMPTS");
                });
        assertThat(accountLockedUntil(account)).isEqualTo(t0.plusSeconds(30));
        // The IP scope is locked too, so a different account on the same IP is blocked.
        assertThatThrownBy(() ->
                        service.checkNotLocked(AuthThrottleService.accountKey("acme-realty", "other@acme.test"), ip))
                .isInstanceOf(ApiException.class);

        // Unlock when the lock expires, then the next failure doubles to 60 seconds.
        clock.advance(Duration.ofSeconds(30));
        service.checkNotLocked(account, ip);
        service.recordFailure(account, ip);
        assertThat(accountLockedUntil(account)).isEqualTo(clock.instant().plusSeconds(60));

        long[] expectedDurations = {120, 240, 480, 900, 900};
        long currentLock = 60;
        for (long expected : expectedDurations) {
            clock.advance(Duration.ofSeconds(currentLock));
            service.checkNotLocked(account, ip);
            service.recordFailure(account, ip);
            assertThat(accountLockedUntil(account)).isEqualTo(clock.instant().plusSeconds(expected));
            currentLock = expected;
        }
        assertThat(accountLockedUntil(account).isBefore(clock.instant().plusSeconds(901)))
                .isTrue();

        // 61 quiet minutes after the last failure reset the counter and the lock.
        clock.advance(Duration.ofMinutes(61));
        service.checkNotLocked(account, ip);
        service.recordFailure(account, ip);
        assertThat(ownerCount("SELECT failure_count FROM auth_throttle WHERE scope = 'ACCOUNT' AND key_hash = '"
                        + account + "'"))
                .isEqualTo(1);
        assertThat(ownerString("SELECT locked_until::text FROM auth_throttle WHERE scope = 'ACCOUNT' AND key_hash = '"
                        + account + "'"))
                .isNull();

        // A successful sign-in clears the account counter.
        service.recordSuccess(account);
        assertThat(ownerCount(
                        "SELECT count(*) FROM auth_throttle WHERE scope = 'ACCOUNT' AND key_hash = '" + account + "'"))
                .isZero();
    }

    @Test
    void ipCounterLocksAfterFailuresAcrossDifferentAccounts() {
        Instant t0 = Instant.parse("2026-12-24T11:00:00Z");
        MutableClock clock = new MutableClock(t0);
        AuthThrottleService service = new AuthThrottleService(jdbc, 5, 30, 900, 60, clock);
        String ip = AuthThrottleService.ipKey("10.0.0.2");
        for (int i = 0; i < 5; i++) {
            String account = AuthThrottleService.accountKey("acme-realty", "guess" + i + "@acme.test");
            service.recordFailure(account, ip);
        }
        assertThatThrownBy(() ->
                        service.checkNotLocked(AuthThrottleService.accountKey("acme-realty", "fresh@acme.test"), ip))
                .isInstanceOf(ApiException.class);
        assertThat(ownerCount("SELECT failure_count FROM auth_throttle WHERE scope = 'IP' AND key_hash = '" + ip + "'"))
                .isEqualTo(5);
    }

    private java.time.Instant accountLockedUntil(String accountHash) {
        try (Connection owner = ownerConnection();
                PreparedStatement statement = owner.prepareStatement(
                        "SELECT locked_until FROM auth_throttle WHERE scope = 'ACCOUNT' AND key_hash = ?")) {
            statement.setString(1, accountHash);
            try (ResultSet rs = statement.executeQuery()) {
                rs.next();
                return rs.getTimestamp(1).toInstant();
            }
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private int ownerCount(String sql) {
        try (Connection owner = ownerConnection();
                PreparedStatement statement = owner.prepareStatement(sql);
                ResultSet rs = statement.executeQuery()) {
            rs.next();
            return rs.getInt(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private String ownerString(String sql) {
        try (Connection owner = ownerConnection();
                PreparedStatement statement = owner.prepareStatement(sql);
                ResultSet rs = statement.executeQuery()) {
            rs.next();
            return rs.getString(1);
        } catch (Exception e) {
            throw new RuntimeException(e);
        }
    }

    private Connection ownerConnection() throws Exception {
        return DriverManager.getConnection(postgres.getJdbcUrl(), "crm_owner", OWNER_PASSWORD);
    }

    private static final class MutableClock extends Clock {
        private Instant instant;

        MutableClock(Instant instant) {
            this.instant = instant;
        }

        void advance(Duration duration) {
            instant = instant.plus(duration);
        }

        @Override
        public ZoneId getZone() {
            return ZoneOffset.UTC;
        }

        @Override
        public Clock withZone(ZoneId zone) {
            return this;
        }

        @Override
        public Instant instant() {
            return instant;
        }
    }
}
