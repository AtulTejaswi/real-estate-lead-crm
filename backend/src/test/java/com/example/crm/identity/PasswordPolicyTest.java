package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;

class PasswordPolicyTest {

    private final PasswordPolicy policy = new PasswordPolicy();

    @Test
    void acceptsStrongPasswordsOfAllowedLength() {
        assertThat(policy.violations("violetorchid")).isEmpty();
        assertThat(policy.violations("m7Qz!kL2#pVx")).isEmpty();
        assertThat(policy.violations("correct horse battery staple 42")).isEmpty();
    }

    @Test
    void acceptsExactlyTwelveAndOneHundredTwentyEightCharacters() {
        assertThat(policy.violations("m7Qz!kL2#pVx")).isEmpty();
        assertThat(policy.violations("m7Qz!kL2#pVx" + "a".repeat(116))).isEmpty();
    }

    @Test
    void rejectsPasswordsShorterThanTwelveCharacters() {
        List<String> problems = policy.violations("short-pass");
        assertThat(problems).hasSize(1);
        assertThat(problems.getFirst()).contains("between 12 and 128");
    }

    @Test
    void rejectsPasswordsLongerThanOneHundredTwentyEightCharacters() {
        List<String> problems = policy.violations("m7Qz!kL2#pVx" + "a".repeat(117));
        assertThat(problems).hasSize(1);
        assertThat(problems.getFirst()).contains("between 12 and 128");
    }

    @Test
    void countsUnicodeCodePointsNotUtf16Units() {
        String twelveLocks = "\uD83D\uDD12".repeat(12);
        assertThat(twelveLocks.length()).isEqualTo(24);
        assertThat(policy.violations(twelveLocks)).isEmpty();
        assertThat(policy.violations("\uD83D\uDD12".repeat(11))).hasSize(1);
    }

    @Test
    void rejectsBlocklistedPasswordsIgnoringCase() {
        List<String> problems = policy.violations("unbelievable");
        assertThat(problems).hasSize(1);
        assertThat(problems.getFirst()).contains("too common");

        assertThat(policy.violations("UNBELIEVABLE"))
                .hasSize(1)
                .first()
                .asString()
                .contains("too common");
    }

    @Test
    void reportsBothLengthAndBlocklistProblems() {
        List<String> problems = policy.violations("password");
        assertThat(problems).hasSize(2);
    }

    @Test
    void rejectsBlankAndNullPasswords() {
        assertThat(policy.violations("            ")).containsExactly("Password is required.");
        assertThat(policy.violations("")).containsExactly("Password is required.");
        assertThat(policy.violations(null)).containsExactly("Password is required.");
    }

    @Test
    void appliesNoCompositionRules() {
        // Twelve lowercase letters with no digit or symbol is accepted when not on the blocklist.
        assertThat(policy.violations("violetorchid")).isEmpty();
    }
}
