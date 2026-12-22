package com.example.crm.identity;

import java.io.BufferedReader;
import java.io.IOException;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Set;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

/**
 * AUTH-05 password rules (NIST SP 800-63B): length-based, common passwords blocked, no
 * composition rules and no forced rotation. Approved defaults (23 Dec 2026): 12 to 128 characters.
 * Length is counted in Unicode code points, so multi-byte characters count as one character.
 */
@Component
public class PasswordPolicy {

    public static final int MIN_LENGTH = 12;
    public static final int MAX_LENGTH = 128;
    private static final String BLOCKLIST_RESOURCE = "security/common-passwords.txt";

    private final Set<String> blocked;

    public PasswordPolicy() {
        this.blocked = loadBlocklist();
    }

    /** Returns human-readable problems; an empty list means the password is accepted. */
    public List<String> violations(String password) {
        List<String> problems = new ArrayList<>();
        if (password == null || password.isBlank()) {
            problems.add("Password is required.");
            return problems;
        }
        int length = password.codePointCount(0, password.length());
        if (length < MIN_LENGTH || length > MAX_LENGTH) {
            problems.add("Password must be between " + MIN_LENGTH + " and " + MAX_LENGTH + " characters long.");
        }
        if (blocked.contains(password.toLowerCase(Locale.ROOT))) {
            problems.add("This password is too common. Choose a less common password.");
        }
        return problems;
    }

    private static Set<String> loadBlocklist() {
        ClassPathResource resource = new ClassPathResource(BLOCKLIST_RESOURCE);
        try (InputStream in = resource.getInputStream();
                BufferedReader reader = new BufferedReader(new InputStreamReader(in, StandardCharsets.UTF_8))) {
            Set<String> words = new HashSet<>();
            String line;
            while ((line = reader.readLine()) != null) {
                String candidate = line.strip().toLowerCase(Locale.ROOT);
                if (!candidate.isEmpty() && !candidate.startsWith("#")) {
                    words.add(candidate);
                }
            }
            if (words.isEmpty()) {
                throw new IllegalStateException("Password blocklist is empty: " + BLOCKLIST_RESOURCE);
            }
            return Collections.unmodifiableSet(words);
        } catch (IOException ex) {
            throw new IllegalStateException("Cannot load password blocklist: " + BLOCKLIST_RESOURCE, ex);
        }
    }
}
