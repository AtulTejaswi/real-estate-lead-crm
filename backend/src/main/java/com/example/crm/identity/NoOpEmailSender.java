package com.example.crm.identity;

import org.springframework.stereotype.Component;

@Component
public class NoOpEmailSender implements EmailSender {

    @Override
    public void send(String to, String subject, String body) {
        // No-op: links returned to Admin who shares out of band
    }
}
