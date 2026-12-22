package com.example.crm.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import org.junit.jupiter.api.Test;
import org.springframework.boot.DefaultApplicationArguments;

class BootstrapOptionsTest {

    private static final String STRONG_PASSWORD = "correct horse battery staple 42";

    @Test
    void parsesRequiredOptionsAndDefaults() {
        BootstrapOptions options = BootstrapOptions.from(new DefaultApplicationArguments(
                "--org-name=Acme Realty",
                "--org-slug=acme-realty",
                "--admin-name=Asha Rao",
                "--admin-email=asha@acme.test",
                "--password-stdin"));

        assertThat(options.organizationName()).isEqualTo("Acme Realty");
        assertThat(options.organizationSlug()).isEqualTo("acme-realty");
        assertThat(options.adminName()).isEqualTo("Asha Rao");
        assertThat(options.adminEmail()).isEqualTo("asha@acme.test");
        assertThat(options.timezone()).isNull();
        assertThat(options.currency()).isNull();
        assertThat(options.passwordFromStdin()).isTrue();
    }

    @Test
    void parsesOptionalFrameworkAndSecurityOptions() {
        BootstrapOptions options = BootstrapOptions.from(new DefaultApplicationArguments(
                "--spring.profiles.active=bootstrap",
                "--org-name=Acme Realty",
                "--org-slug=acme-realty",
                "--admin-name=Asha Rao",
                "--admin-email=asha@acme.test",
                "--timezone=Asia/Kolkata",
                "--currency=INR"));

        assertThat(options.timezone()).isEqualTo("Asia/Kolkata");
        assertThat(options.currency()).isEqualTo("INR");
        assertThat(options.passwordFromStdin()).isFalse();
    }

    @Test
    void failsOnMissingRequiredOption() {
        assertThatThrownBy(() -> BootstrapOptions.from(new DefaultApplicationArguments(
                        "--org-name=Acme Realty", "--admin-name=Asha Rao", "--admin-email=asha@acme.test")))
                .isInstanceOf(BootstrapException.class)
                .hasMessage("Missing required option: --org-slug=<value>");
    }

    @Test
    void failsOnRepeatedOption() {
        assertThatThrownBy(() -> BootstrapOptions.from(new DefaultApplicationArguments(
                        "--org-name=Acme Realty",
                        "--org-slug=acme-realty",
                        "--org-slug=other-realty",
                        "--admin-name=Asha Rao",
                        "--admin-email=asha@acme.test")))
                .isInstanceOf(BootstrapException.class)
                .hasMessage("Option --org-slug was given more than once.");
    }

    @Test
    void failsOnUnknownOption() {
        assertThatThrownBy(() -> BootstrapOptions.from(new DefaultApplicationArguments(
                        "--org-name=Acme Realty",
                        "--org-slug=acme-realty",
                        "--admin-name=Asha Rao",
                        "--admin-email=asha@acme.test",
                        "--passwrd=typo")))
                .isInstanceOf(BootstrapException.class)
                .hasMessage("Unknown option: --passwrd");
    }

    @Test
    void convertsToRequestWithoutLeakingThePasswordInToString() {
        BootstrapOptions options = BootstrapOptions.from(new DefaultApplicationArguments(
                "--org-name=Acme Realty",
                "--org-slug=acme-realty",
                "--admin-name=Asha Rao",
                "--admin-email=asha@acme.test"));
        BootstrapRequest request = options.toRequest(STRONG_PASSWORD);

        assertThat(request.password()).isEqualTo(STRONG_PASSWORD);
        assertThat(request.organizationSlug()).isEqualTo("acme-realty");
        assertThat(request.toString()).contains("password=***").doesNotContain(STRONG_PASSWORD);
    }
}
