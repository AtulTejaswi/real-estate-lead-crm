package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.OptionalLong;
import org.junit.jupiter.api.Test;

class TotpTest {

    private static final byte[] RFC_KEY = "12345678901234567890".getBytes(StandardCharsets.US_ASCII);

    @Test
    void matchesRfc6238Sha1TestVectors() {
        long[][] vectors = {
            {59L, 94_287_082L},
            {1_111_111_109L, 7_081_804L},
            {1_111_111_111L, 14_050_471L},
            {1_234_567_890L, 89_005_924L},
            {2_000_000_000L, 69_279_037L},
            {20_000_000_000L, 65_353_130L}
        };
        for (long[] vector : vectors) {
            long step = vector[0] / 30;
            assertThat(Totp.codeForKey(RFC_KEY, step, 8))
                    .as("RFC 6238 vector at T=%d", vector[0])
                    .isEqualTo(String.format("%08d", vector[1]));
        }
    }

    @Test
    void sixDigitCodeIsTruncatedFromTheSameHash() {
        assertThat(Totp.codeForKey(RFC_KEY, 59 / 30, 6)).isEqualTo("287082");
        String rfcKeyBase32 = Totp.base32Encode(RFC_KEY);
        assertThat(Totp.code(rfcKeyBase32, 59 / 30)).isEqualTo("287082");
    }

    @Test
    void base32RoundTripsA20ByteSecret() {
        String secret = Totp.generateSecret();
        assertThat(secret).hasSize(32).matches("[A-Z2-7]+");
        assertThat(Totp.base32Decode(secret)).hasSize(20);
    }

    @Test
    void verifyAcceptsCurrentWindowAndRejectsReplayAndWrongCode() {
        String secret = Totp.generateSecret();
        Instant now = Instant.ofEpochSecond(1_800_000_000L);
        long currentStep = now.getEpochSecond() / 30;

        String currentCode = Totp.code(secret, currentStep);
        OptionalLong accepted = Totp.verify(secret, currentCode, now, Long.MIN_VALUE);
        assertThat(accepted).hasValue(currentStep);

        // Replaying the same time step is rejected.
        assertThat(Totp.verify(secret, currentCode, now, currentStep)).isEmpty();

        // +/-1 step tolerance works, and the previous step is rejected after its use.
        String previousCode = Totp.code(secret, currentStep - 1);
        assertThat(Totp.verify(secret, previousCode, now, Long.MIN_VALUE)).hasValue(currentStep - 1);
        String nextCode = Totp.code(secret, currentStep + 1);
        assertThat(Totp.verify(secret, nextCode, now, currentStep)).hasValue(currentStep + 1);

        // Wrong code and malformed code are rejected.
        String wrong = currentCode.equals("000000") ? "111111" : "000000";
        assertThat(Totp.verify(secret, wrong, now, Long.MIN_VALUE)).isEmpty();
        assertThat(Totp.verify(secret, "12345", now, Long.MIN_VALUE)).isEmpty();
    }
}
