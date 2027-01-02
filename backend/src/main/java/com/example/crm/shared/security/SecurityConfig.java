package com.example.crm.shared.security;

import com.example.crm.shared.web.ProblemResponses;
import jakarta.servlet.DispatcherType;
import javax.sql.DataSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.web.servlet.FilterRegistrationBean;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Primary;
import org.springframework.http.HttpMethod;
import org.springframework.http.HttpStatus;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.security.web.csrf.CookieCsrfTokenRepository;
import org.springframework.security.web.csrf.CsrfTokenRepository;
import org.springframework.transaction.PlatformTransactionManager;

@Configuration
@EnableWebSecurity
public class SecurityConfig {

    private final JwtAuthenticationFilter jwtAuthenticationFilter;

    @Autowired
    public SecurityConfig(JwtAuthenticationFilter jwtAuthenticationFilter) {
        this.jwtAuthenticationFilter = jwtAuthenticationFilter;
    }

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.csrfTokenRepository(csrfTokenRepository())
                        .ignoringRequestMatchers(
                                "/api/v1/auth/login",
                                "/api/v1/auth/workspace",
                                "/api/v1/auth/refresh",
                                "/api/v1/auth/logout",
                                "/api/v1/auth/logout-all",
                                "/api/v1/auth/password/forgot",
                                "/api/v1/auth/password/reset",
                                "/api/v1/auth/invitations/accept",
                                "/api/v1/auth/mfa/verify",
                                "/api/v1/me",
                                "/api/v1/me/**",
                                "/api/v1/users/**",
                                "/api/v1/teams/**",
                                "/api/v1/leads/**",
                                "/api/v1/stages/**",
                                "/api/v1/sources/**",
                                "/api/v1/lost-reasons/**",
                                "/api/v1/tags/**",
                                "/api/v1/property-types/**",
                                "/api/v1/follow-ups/**",
                                "/api/v1/site-visits/**",
                                "/api/v1/notifications/**",
                                "/api/v1/properties/**",
                                "/api/v1/attachments/**",
                                "/api/v1/saved-views/**",
                                "/api/v1/imports/**",
                                "/api/v1/exports/**",
                                "/api/v1/settings",
                                "/api/v1/settings/**",
                                "/api/v1/privacy-requests/**",
                                "/api/v1/app-config"))
                .authorizeHttpRequests(authz -> authz.dispatcherTypeMatchers(DispatcherType.ERROR)
                        .permitAll()
                        .requestMatchers(
                                "/api/v1/auth/login",
                                "/api/v1/auth/workspace",
                                "/api/v1/auth/refresh",
                                "/api/v1/auth/logout",
                                "/api/v1/auth/logout-all",
                                "/api/v1/auth/password/forgot",
                                "/api/v1/auth/password/reset",
                                "/api/v1/auth/invitations/accept",
                                "/api/v1/auth/mfa/verify",
                                "/api/v1/app-config",
                                "/error")
                        .permitAll()
                        .requestMatchers("/actuator/health/**", "/actuator/info")
                        .permitAll()
                        .requestMatchers("/api/v1/me", "/api/v1/me/**")
                        .authenticated()
                        .requestMatchers(HttpMethod.GET, "/api/v1/attachments/*/download-url")
                        .permitAll()
                        .requestMatchers(HttpMethod.GET, "/api/v1/exports/*")
                        .permitAll()
                        .requestMatchers(
                                "/api/v1/users/**",
                                "/api/v1/teams/**",
                                "/api/v1/leads/**",
                                "/api/v1/stages/**",
                                "/api/v1/sources/**",
                                "/api/v1/lost-reasons/**",
                                "/api/v1/tags/**",
                                "/api/v1/property-types/**",
                                "/api/v1/follow-ups/**",
                                "/api/v1/site-visits/**",
                                "/api/v1/notifications",
                                "/api/v1/notifications/**",
                                "/api/v1/properties/**",
                                "/api/v1/attachments/**",
                                "/api/v1/saved-views/**",
                                "/api/v1/imports/**",
                                "/api/v1/exports/**",
                                "/api/v1/reports/**",
                                "/api/v1/settings",
                                "/api/v1/settings/**",
                                "/api/v1/privacy-requests",
                                "/api/v1/privacy-requests/**",
                                "/api/v1/audit-events")
                        .authenticated()
                        // Deny by default: a new route stays closed until it is added here and to the matrix test.
                        .anyRequest()
                        .denyAll())
                .sessionManagement(sess -> sess.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .exceptionHandling(exc ->
                        exc.authenticationEntryPoint((request, response, authException) -> ProblemResponses.write(
                                response, HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.")))
                .addFilterBefore(jwtAuthenticationFilter, UsernamePasswordAuthenticationFilter.class);

        return http.build();
    }

    /** Runs once inside the security chain; stop the servlet container from registering it again. */
    @Bean
    public FilterRegistrationBean<JwtAuthenticationFilter> jwtAuthenticationFilterRegistration(
            JwtAuthenticationFilter filter) {
        FilterRegistrationBean<JwtAuthenticationFilter> registration = new FilterRegistrationBean<>(filter);
        registration.setEnabled(false);
        return registration;
    }

    @Bean
    @Primary
    public PlatformTransactionManager transactionManager(DataSource dataSource) {
        return new TenantTransactionManager(dataSource);
    }

    @Bean
    public CsrfTokenRepository csrfTokenRepository() {
        CookieCsrfTokenRepository repository = new CookieCsrfTokenRepository();
        // The web session CSRF cookie is owned by AuthController (HMAC bound to the refresh
        // cookie). A separate name stops Spring Security from clearing that cookie on every
        // API response, which broke refresh after a page reload.
        repository.setCookieName("xsrf_token");
        return repository;
    }

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new org.springframework.security.crypto.argon2.Argon2PasswordEncoder(16, 32, 1, 19456, 2);
    }
}
