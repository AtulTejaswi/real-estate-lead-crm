package com.example.crm.report;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import org.springframework.http.HttpStatus;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** Phase 8: dashboard and report routes (REP-01..REP-10). */
@RestController
@RequestMapping("/api/v1/reports")
public class ReportController {

    private final ReportService reportService;
    private final JwtService jwtService;

    public ReportController(ReportService reportService, JwtService jwtService) {
        this.reportService = reportService;
        this.jwtService = jwtService;
    }

    @GetMapping("/dashboard")
    public ReportService.DashboardResponse dashboard(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decode(authHeader);
        return reportService.dashboard(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), from, to);
    }

    @GetMapping("/by-source")
    public ReportService.SourceReportResponse bySource(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decode(authHeader);
        return reportService.bySource(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), from, to);
    }

    @GetMapping("/by-stage")
    public ReportService.StageReportResponse byStage(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return reportService.byStage(jwtService.getOrgId(jwt), jwtService.getUserId(jwt));
    }

    @GetMapping("/trend")
    public ReportService.TrendResponse trend(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decode(authHeader);
        return reportService.trend(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), from, to);
    }

    @GetMapping("/conversion")
    public ReportService.ConversionResponse conversion(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decode(authHeader);
        return reportService.conversion(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), from, to);
    }

    @GetMapping("/agents")
    public ReportService.AgentReportResponse agents(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(required = false) String from,
            @RequestParam(required = false) String to) {
        Jwt jwt = decode(authHeader);
        return reportService.agents(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), from, to);
    }

    private Jwt decode(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHENTICATED", "Authentication required.");
        }
    }
}
