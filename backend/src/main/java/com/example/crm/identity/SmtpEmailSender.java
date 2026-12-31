package com.example.crm.identity;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;

/**
 * Sends account emails through SMTP. Delivery failures are logged without recipient addresses so
 * the API response stays identical for known and unknown accounts and no contact data leaks to logs.
 */
public class SmtpEmailSender implements EmailSender {

    private static final Logger log = LoggerFactory.getLogger(SmtpEmailSender.class);

    private final JavaMailSender mailSender;
    private final String from;

    public SmtpEmailSender(JavaMailSender mailSender, String from) {
        this.mailSender = mailSender;
        this.from = from;
    }

    @Override
    public void send(String to, String subject, String body) {
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(from);
        message.setTo(to);
        message.setSubject(subject);
        message.setText(body);
        try {
            mailSender.send(message);
        } catch (RuntimeException e) {
            // Never include the exception message: some mail errors echo the recipient address.
            log.warn(
                    "Email delivery failed for subject '{}' ({})",
                    subject,
                    e.getClass().getSimpleName());
        }
    }
}
