package com.example.crm.identity;

/** Development fallback when no SMTP host is configured. */
public class NoOpEmailSender implements EmailSender {

    @Override
    public void send(String to, String subject, String body) {
        // No-op: links returned to the Admin who shares them out of band.
    }
}
