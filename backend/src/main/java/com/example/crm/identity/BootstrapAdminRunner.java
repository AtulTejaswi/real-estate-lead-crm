package com.example.crm.identity;

import java.io.BufferedReader;
import java.io.Console;
import java.io.IOException;
import java.io.InputStreamReader;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.ExitCodeGenerator;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;

/**
 * AUTH-02 one-time command, active only with {@code --spring.profiles.active=bootstrap}. The
 * password is read from an interactive console prompt or, when piped, from stdin with
 * {@code --password-stdin}. A password is never accepted as a command-line value because it would
 * show in the process list and shell history.
 */
@Service
@Profile("bootstrap")
public class BootstrapAdminRunner implements ApplicationRunner, ExitCodeGenerator {

    private final BootstrapAdminService service;
    private int exitCode = 0;

    public BootstrapAdminRunner(BootstrapAdminService service) {
        this.service = service;
    }

    @Override
    public void run(ApplicationArguments args) {
        try {
            BootstrapOptions options = BootstrapOptions.from(args);
            char[] password = readPassword(options.passwordFromStdin());
            try {
                BootstrapResult result = service.bootstrap(options.toRequest(new String(password)));
                System.out.println(
                        "OK: organisation '" + result.organizationSlug() + "' and its first Admin were created.");
                System.out.println("The Admin must enrol MFA at first sign-in.");
            } finally {
                Arrays.fill(password, '\0');
            }
        } catch (BootstrapException ex) {
            System.err.println("FAIL: " + ex.getMessage());
            exitCode = 1;
        }
    }

    @Override
    public int getExitCode() {
        return exitCode;
    }

    private static char[] readPassword(boolean fromStdin) {
        if (fromStdin) {
            try (BufferedReader reader = new BufferedReader(new InputStreamReader(System.in, StandardCharsets.UTF_8))) {
                String line = reader.readLine();
                if (line == null || line.isEmpty()) {
                    throw new BootstrapException("No password was provided on stdin.");
                }
                return line.toCharArray();
            } catch (IOException ex) {
                throw new BootstrapException("Could not read the password from stdin.");
            }
        }
        // JDK 22+ returns a Console object even when input is not a terminal; isTerminal() tells the truth.
        Console console = System.console();
        if (!console.isTerminal()) {
            throw new BootstrapException(
                    "No interactive console. Pipe the password on stdin and add --password-stdin.");
        }
        char[] first = console.readPassword("Password for the first Admin: ");
        if (first == null || first.length == 0) {
            throw new BootstrapException("No password was entered.");
        }
        char[] second = console.readPassword("Repeat password: ");
        if (second == null || !Arrays.equals(first, second)) {
            Arrays.fill(first, '\0');
            if (second != null) {
                Arrays.fill(second, '\0');
            }
            throw new BootstrapException("Passwords do not match.");
        }
        Arrays.fill(second, '\0');
        return first;
    }
}
