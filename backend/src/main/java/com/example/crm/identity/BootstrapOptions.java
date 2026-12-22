package com.example.crm.identity;

import java.util.List;
import java.util.Set;
import org.springframework.boot.ApplicationArguments;

/** Parses the command-line options of the {@code bootstrap} profile. */
public record BootstrapOptions(
        String organizationName,
        String organizationSlug,
        String adminName,
        String adminEmail,
        String timezone,
        String currency,
        boolean passwordFromStdin) {

    private static final Set<String> KNOWN_OPTIONS =
            Set.of("org-name", "org-slug", "admin-name", "admin-email", "timezone", "currency", "password-stdin");

    public static BootstrapOptions from(ApplicationArguments args) {
        for (String name : args.getOptionNames()) {
            boolean frameworkOption =
                    name.startsWith("spring.") || name.startsWith("logging.") || name.startsWith("management.");
            if (!KNOWN_OPTIONS.contains(name) && !frameworkOption) {
                throw new BootstrapException("Unknown option: --" + name);
            }
        }
        return new BootstrapOptions(
                required(args, "org-name"),
                required(args, "org-slug"),
                required(args, "admin-name"),
                required(args, "admin-email"),
                optional(args, "timezone"),
                optional(args, "currency"),
                args.containsOption("password-stdin"));
    }

    public BootstrapRequest toRequest(String password) {
        return new BootstrapRequest(
                organizationName, organizationSlug, adminName, adminEmail, password, timezone, currency);
    }

    private static String required(ApplicationArguments args, String name) {
        String value = optional(args, name);
        if (value == null || value.isBlank()) {
            throw new BootstrapException("Missing required option: --" + name + "=<value>");
        }
        return value;
    }

    private static String optional(ApplicationArguments args, String name) {
        List<String> values = args.getOptionValues(name);
        if (values == null || values.isEmpty()) {
            return null;
        }
        if (values.size() > 1) {
            throw new BootstrapException("Option --" + name + " was given more than once.");
        }
        return values.getFirst();
    }
}
