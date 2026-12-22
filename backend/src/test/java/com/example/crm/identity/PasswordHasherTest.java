package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class PasswordHasherTest {

    private final PasswordHasher hasher = new PasswordHasher();

    @Test
    void hashesWithArgon2idAndVerifiesThePassword() {
        String raw = "correct horse battery staple 42";
        String encoded = hasher.hash(raw);

        assertThat(encoded).isNotBlank().isNotEqualTo(raw).doesNotContain(raw);
        assertThat(encoded).startsWith("$argon2id$");
        assertThat(hasher.matches(raw, encoded)).isTrue();
        assertThat(hasher.matches("wrong password 1234", encoded)).isFalse();
    }

    @Test
    void usesAFreshSaltForEachHash() {
        String raw = "correct horse battery staple 42";
        String first = hasher.hash(raw);
        String second = hasher.hash(raw);

        assertThat(first).isNotEqualTo(second);
        assertThat(hasher.matches(raw, first)).isTrue();
        assertThat(hasher.matches(raw, second)).isTrue();
    }

    @Test
    void rejectsNullAndBlankInputs() {
        String encoded = hasher.hash("correct horse battery staple 42");

        assertThat(hasher.matches(null, encoded)).isFalse();
        assertThat(hasher.matches("correct horse battery staple 42", null)).isFalse();
        assertThat(hasher.matches("correct horse battery staple 42", "  ")).isFalse();
    }
}
