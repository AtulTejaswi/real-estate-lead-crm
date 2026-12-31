package com.example.crm.identity;

import java.nio.charset.StandardCharsets;
import java.util.Properties;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.mail.javamail.JavaMailSenderImpl;

/**
 * Chooses the email sender: SMTP when {@code crm.mail.host} is set, otherwise a no-op sender for
 * local development. The production profile requires a real SMTP host (ProductionSecurityGuard).
 */
@Configuration
public class MailConfig {

    @Bean
    public EmailSender emailSender(
            @Value("${crm.mail.host:}") String host,
            @Value("${crm.mail.port:587}") int port,
            @Value("${crm.mail.username:}") String username,
            @Value("${crm.mail.password:}") String password,
            @Value("${crm.mail.from:}") String from,
            @Value("${crm.mail.starttls:true}") boolean starttls,
            @Value("${crm.mail.ssl:false}") boolean ssl,
            @Value("${crm.mail.timeout-ms:10000}") int timeoutMs) {
        if (host == null || host.isBlank()) {
            return new NoOpEmailSender();
        }
        if (from == null || from.isBlank()) {
            throw new IllegalStateException("crm.mail.from (MAIL_FROM) is required when crm.mail.host is set.");
        }
        JavaMailSender mailSender = javaMailSender(host.strip(), port, username, password, starttls, ssl, timeoutMs);
        return new SmtpEmailSender(mailSender, from.strip());
    }

    static JavaMailSender javaMailSender(
            String host, int port, String username, String password, boolean starttls, boolean ssl, int timeoutMs) {
        JavaMailSenderImpl sender = new JavaMailSenderImpl();
        sender.setHost(host);
        sender.setPort(port);
        sender.setDefaultEncoding(StandardCharsets.UTF_8.name());
        boolean auth = username != null && !username.isBlank();
        if (auth) {
            sender.setUsername(username);
            sender.setPassword(password);
        }
        Properties props = sender.getJavaMailProperties();
        props.put("mail.transport.protocol", "smtp");
        props.put("mail.smtp.auth", Boolean.toString(auth));
        props.put("mail.smtp.starttls.enable", Boolean.toString(starttls));
        props.put("mail.smtp.ssl.enable", Boolean.toString(ssl));
        props.put("mail.smtp.connectiontimeout", Integer.toString(timeoutMs));
        props.put("mail.smtp.timeout", Integer.toString(timeoutMs));
        props.put("mail.smtp.writetimeout", Integer.toString(timeoutMs));
        return sender;
    }
}
