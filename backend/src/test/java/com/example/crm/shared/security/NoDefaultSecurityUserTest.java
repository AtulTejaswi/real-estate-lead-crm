package com.example.crm.shared.security;

import static org.assertj.core.api.Assertions.assertThat;

import com.example.crm.CrmApplication;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.security.core.userdetails.UserDetailsService;

/**
 * Guards the Phase 10 follow-up: Spring Boot's default in-memory user must stay disabled, so the API
 * creates no unused user and its startup log never prints "Using generated security password".
 */
@ExtendWith(OutputCaptureExtension.class)
class NoDefaultSecurityUserTest {

    @Test
    void startupCreatesNoDefaultUserAndLogsNoGeneratedPassword(CapturedOutput output) {
        // Pass the port as a command-line argument so application.yml (SERVER_PORT/default 8080)
        // cannot override it and collide with a local stack on 8080.
        try (ConfigurableApplicationContext context = new SpringApplicationBuilder(CrmApplication.class)
                .profiles("smoke")
                .run("--server.port=0")) {
            assertThat(context.getBeansOfType(UserDetailsService.class)).isEmpty();
        }
        assertThat(output.getAll())
                .doesNotContain("Using generated security password")
                .doesNotContain("generated security password");
    }
}
