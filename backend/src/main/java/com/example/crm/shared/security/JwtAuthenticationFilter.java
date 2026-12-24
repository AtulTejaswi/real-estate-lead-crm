package com.example.crm.shared.security;

import com.example.crm.shared.web.ProblemResponses;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtService jwtService;
    private final UserContextReloader userContextReloader;

    public JwtAuthenticationFilter(JwtService jwtService, UserContextReloader userContextReloader) {
        this.jwtService = jwtService;
        this.userContextReloader = userContextReloader;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {

        String path = request.getRequestURI();
        String method = request.getMethod();

        if (isPublicEndpoint(path, method)) {
            filterChain.doFilter(request, response);
            return;
        }

        String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            SecurityContextHolder.clearContext();
            filterChain.doFilter(request, response);
            return;
        }

        String token = authHeader.substring(7);
        try {
            org.springframework.security.oauth2.jwt.Jwt jwt = jwtService.decodeToken(token);

            if (!"access".equals(jwtService.getTokenType(jwt))) {
                ProblemResponses.write(
                        response, HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
                return;
            }

            UUID userId = jwtService.getUserId(jwt);
            UUID orgId = jwtService.getOrgId(jwt);
            String role = jwtService.getRole(jwt);
            int tokenVersion = jwtService.getTokenVersion(jwt);

            TenantTransactionManager.setCurrentOrganization(orgId);
            userContextReloader.reloadUserContext(userId, orgId, tokenVersion, jwtService.getSessionId(jwt));

            if (jwtService.isRestricted(jwt) && !isRestrictedAllowed(path, method)) {
                SecurityContextHolder.clearContext();
                TenantTransactionManager.clearCurrentOrganization();
                ProblemResponses.write(response, HttpStatus.FORBIDDEN, "MFA_REQUIRED", "MFA enrolment is required.");
                return;
            }

            var authority = List.of(new SimpleGrantedAuthority("ROLE_" + role));
            var authentication = new UsernamePasswordAuthenticationToken(userId, null, authority);

            SecurityContextHolder.getContext().setAuthentication(authentication);

            filterChain.doFilter(request, response);

            TenantTransactionManager.clearCurrentOrganization();

        } catch (Exception e) {
            SecurityContextHolder.clearContext();
            TenantTransactionManager.clearCurrentOrganization();
            ProblemResponses.write(response, HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
    }

    private boolean isRestrictedAllowed(String path, String method) {
        if ("GET".equals(method) && "/api/v1/me".equals(path)) {
            return true;
        }
        return "POST".equals(method) && ("/api/v1/me/mfa".equals(path) || "/api/v1/auth/logout".equals(path));
    }

    private boolean isPublicEndpoint(String path, String method) {
        if ((path.startsWith("/api/v1/auth/login") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/refresh") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/logout") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/logout-all") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/password/forgot") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/password/reset") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/invitations/accept") && "POST".equals(method))
                || (path.startsWith("/api/v1/auth/mfa/verify") && "POST".equals(method))
                || path.startsWith("/api/v1/swagger")
                || path.startsWith("/api/v1/v3")
                || path.startsWith("/webjars")) {
            return true;
        }
        return false;
    }
}
