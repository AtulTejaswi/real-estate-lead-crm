package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;

import org.junit.jupiter.api.Test;
import org.mockito.ArgumentCaptor;
import org.springframework.mail.MailSendException;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;

class SmtpEmailSenderTest {

    @Test
    void sendsFromConfiguredAddressWithSubjectAndBody() {
        JavaMailSender mailSender = mock(JavaMailSender.class);
        SmtpEmailSender sender = new SmtpEmailSender(mailSender, "no-reply@acme.test");

        sender.send("agent@acme.test", "Reset your password", "https://crm.acme.test/reset-password?token=abc");

        ArgumentCaptor<SimpleMailMessage> captor = ArgumentCaptor.forClass(SimpleMailMessage.class);
        verify(mailSender).send(captor.capture());
        SimpleMailMessage message = captor.getValue();
        assertThat(message.getFrom()).isEqualTo("no-reply@acme.test");
        assertThat(message.getTo()).containsExactly("agent@acme.test");
        assertThat(message.getSubject()).isEqualTo("Reset your password");
        assertThat(message.getText()).isEqualTo("https://crm.acme.test/reset-password?token=abc");
    }

    @Test
    void swallowsDeliveryErrorsSoAccountFlowsStaySilent() {
        JavaMailSender mailSender = mock(JavaMailSender.class);
        doThrow(new MailSendException("agent@acme.test rejected"))
                .when(mailSender)
                .send(any(SimpleMailMessage.class));
        SmtpEmailSender sender = new SmtpEmailSender(mailSender, "no-reply@acme.test");

        assertThatCode(() -> sender.send("agent@acme.test", "Reset your password", "link"))
                .doesNotThrowAnyException();
    }

    @Test
    void mailConfigUsesNoOpWithoutHostAndRequiresFromWithHost() {
        MailConfig config = new MailConfig();
        assertThat(config.emailSender("", 587, "", "", "", true, false, 10000)).isInstanceOf(NoOpEmailSender.class);
        assertThatThrownBy(() -> config.emailSender("smtp.acme.test", 587, "", "", "", true, false, 10000))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("MAIL_FROM");
        assertThat(config.emailSender("smtp.acme.test", 587, "user", "secret", "no-reply@acme.test", true, false, 5000))
                .isInstanceOf(SmtpEmailSender.class);
    }
}
