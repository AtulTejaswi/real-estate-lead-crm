package com.example.crm.identity;

/**
 * Email sender port (AUTH-04, D4). When {@code crm.mail.host} is blank the no-op implementation is
 * used and links are returned to the Admin who shares them out of band. With an SMTP host
 * configured, {@link SmtpEmailSender} delivers invitations and password reset emails.
 */
public interface EmailSender {
    void send(String to, String subject, String body);
}
