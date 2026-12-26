package com.example.crm.identity;

import java.security.SecureRandom;
import java.util.Base64;
import java.util.LinkedHashMap;
import java.util.Map;
import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

/**
 * AES-256-GCM encryption for TOTP secrets; stores IV || ciphertext+tag.
 *
 * <p>Each key has a version. New ciphertext uses the current key version and the version is stored
 * beside it in {@code mfa_credential.key_version}. Older key versions can stay configured in {@code
 * crm.auth.mfa-encryption-old-keys} so existing secrets still decrypt after a key rotation.
 */
@Component
public class SecretCipher {

    private static final int IV_BYTES = 12;
    private static final int TAG_BITS = 128;
    private static final int KEY_BYTES = 32;

    private final Map<Integer, SecretKeySpec> keys = new LinkedHashMap<>();
    private final int currentKeyVersion;
    private final SecureRandom random = new SecureRandom();

    @Autowired
    public SecretCipher(
            @Value("${crm.auth.mfa-encryption-key}") String base64Key,
            @Value("${crm.auth.mfa-encryption-key-version:1}") int currentKeyVersion,
            @Value("${crm.auth.mfa-encryption-old-keys:}") String oldKeys) {
        if (currentKeyVersion < 1) {
            throw new IllegalStateException("crm.auth.mfa-encryption-key-version must be 1 or higher.");
        }
        this.currentKeyVersion = currentKeyVersion;
        keys.put(currentKeyVersion, parseKey(base64Key, "crm.auth.mfa-encryption-key"));
        if (oldKeys != null && !oldKeys.isBlank()) {
            for (String entry : oldKeys.split(",", -1)) {
                String trimmed = entry.trim();
                if (trimmed.isEmpty()) {
                    continue;
                }
                int sep = trimmed.indexOf(':');
                if (sep <= 0 || sep == trimmed.length() - 1) {
                    throw new IllegalStateException("crm.auth.mfa-encryption-old-keys entries must be version:base64.");
                }
                int version;
                try {
                    version = Integer.parseInt(trimmed.substring(0, sep).trim());
                } catch (NumberFormatException e) {
                    throw new IllegalStateException("crm.auth.mfa-encryption-old-keys version must be a number.", e);
                }
                if (version < 1 || version == currentKeyVersion) {
                    throw new IllegalStateException(
                            "crm.auth.mfa-encryption-old-keys version must be positive and different from the current version.");
                }
                if (keys.containsKey(version)) {
                    throw new IllegalStateException(
                            "crm.auth.mfa-encryption-old-keys lists version " + version + " twice.");
                }
                keys.put(
                        version,
                        parseKey(
                                trimmed.substring(sep + 1).trim(),
                                "crm.auth.mfa-encryption-old-keys version " + version));
            }
        }
    }

    /** Single-key constructor for tests and simple callers. */
    public SecretCipher(String base64Key) {
        this(base64Key, 1, "");
    }

    private static SecretKeySpec parseKey(String base64Key, String name) {
        byte[] keyBytes;
        try {
            keyBytes = Base64.getDecoder().decode(base64Key);
        } catch (IllegalArgumentException e) {
            throw new IllegalStateException(name + " must be valid Base64.", e);
        }
        if (keyBytes.length != KEY_BYTES) {
            throw new IllegalStateException(name + " must be 32 bytes (AES-256).");
        }
        return new SecretKeySpec(keyBytes, "AES");
    }

    public int currentKeyVersion() {
        return currentKeyVersion;
    }

    public byte[] encrypt(byte[] plaintext) {
        return encrypt(currentKeyVersion, plaintext);
    }

    private byte[] encrypt(int keyVersion, byte[] plaintext) {
        SecretKeySpec key = keys.get(keyVersion);
        if (key == null) {
            throw new IllegalStateException("No MFA encryption key for version " + keyVersion + ".");
        }
        try {
            byte[] iv = new byte[IV_BYTES];
            random.nextBytes(iv);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.ENCRYPT_MODE, key, new GCMParameterSpec(TAG_BITS, iv));
            byte[] ciphertext = cipher.doFinal(plaintext);
            byte[] out = new byte[IV_BYTES + ciphertext.length];
            System.arraycopy(iv, 0, out, 0, IV_BYTES);
            System.arraycopy(ciphertext, 0, out, IV_BYTES, ciphertext.length);
            return out;
        } catch (Exception e) {
            throw new IllegalStateException("Cannot encrypt secret.", e);
        }
    }

    /** Decrypts data encrypted with the current key version. */
    public byte[] decrypt(byte[] data) {
        return decrypt(currentKeyVersion, data);
    }

    public byte[] decrypt(int keyVersion, byte[] data) {
        SecretKeySpec key = keys.get(keyVersion);
        if (key == null) {
            throw new IllegalStateException("No MFA encryption key for version " + keyVersion + ".");
        }
        try {
            if (data == null || data.length <= IV_BYTES) {
                throw new IllegalArgumentException("Ciphertext is too short.");
            }
            byte[] iv = new byte[IV_BYTES];
            System.arraycopy(data, 0, iv, 0, IV_BYTES);
            byte[] ciphertext = new byte[data.length - IV_BYTES];
            System.arraycopy(data, IV_BYTES, ciphertext, 0, ciphertext.length);
            Cipher cipher = Cipher.getInstance("AES/GCM/NoPadding");
            cipher.init(Cipher.DECRYPT_MODE, key, new GCMParameterSpec(TAG_BITS, iv));
            return cipher.doFinal(ciphertext);
        } catch (Exception e) {
            throw new IllegalStateException("Cannot decrypt secret.", e);
        }
    }
}
