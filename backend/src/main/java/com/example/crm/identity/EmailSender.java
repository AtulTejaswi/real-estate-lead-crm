package com.example.crm.identity;

/**
 * Email sender port (AUTH-04, D4). Default implementation is no-op: links are returned to the Admin
 * who shares them out of band. SMTP adapter added later behind the same interface.
 */
public interface EmailSender {
    void send(String to, String subject, String body);
}
