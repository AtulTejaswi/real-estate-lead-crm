package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;

class SecretCipherTest {

    private static final String KEY = "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=";

    @Test
    void encryptsWithRandomIvAndDecrypts() {
        SecretCipher cipher = new SecretCipher(KEY);
        byte[] plaintext = "JBSWY3DPEHPK3PXP".getBytes(StandardCharsets.US_ASCII);

        byte[] first = cipher.encrypt(plaintext);
        byte[] second = cipher.encrypt(plaintext);

        assertThat(first).isNotEqualTo(plaintext);
        assertThat(first).isNotEqualTo(second);
        assertThat(new String(cipher.decrypt(first), StandardCharsets.US_ASCII)).isEqualTo("JBSWY3DPEHPK3PXP");
    }

    @Test
    void rejectsTamperedCiphertextAndWrongKey() {
        SecretCipher cipher = new SecretCipher(KEY);
        byte[] encrypted = cipher.encrypt("secret".getBytes(StandardCharsets.US_ASCII));
        encrypted[encrypted.length - 1] ^= 1;
        assertThatThrownBy(() -> cipher.decrypt(encrypted)).isInstanceOf(IllegalStateException.class);

        SecretCipher other = new SecretCipher("YW5vdGhlci0zMi1ieXRlLWtleS1mb3ItdGVzdHMhISE=");
        byte[] valid = cipher.encrypt("secret".getBytes(StandardCharsets.US_ASCII));
        assertThatThrownBy(() -> other.decrypt(valid)).isInstanceOf(IllegalStateException.class);
    }
}
