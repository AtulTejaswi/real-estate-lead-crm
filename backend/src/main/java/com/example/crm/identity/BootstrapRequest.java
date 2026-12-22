package com.example.crm.identity;

/** Input for the one-time first-admin command. The password is never written by {@link #toString()}. */
public record BootstrapRequest(
        String organizationName,
        String organizationSlug,
        String adminName,
        String adminEmail,
        String password,
        String timezone,
        String currency) {

    @Override
    public String toString() {
        return "BootstrapRequest[organizationName=" + organizationName + ", organizationSlug=" + organizationSlug
                + ", adminName=" + adminName + ", adminEmail=" + adminEmail + ", password=***, timezone=" + timezone
                + ", currency=" + currency + "]";
    }
}
