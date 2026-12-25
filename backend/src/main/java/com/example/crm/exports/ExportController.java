package com.example.crm.exports;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

/** LEAD-07: CSV export jobs with a short-lived signed download link. */
@RestController
@RequestMapping("/api/v1/exports")
public class ExportController {

    private final ExportService exportService;
    private final JwtService jwtService;

    public ExportController(ExportService exportService, JwtService jwtService) {
        this.exportService = exportService;
        this.jwtService = jwtService;
    }

    @PostMapping
    public ResponseEntity<ExportService.ExportJobResponse> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        String baseUrl =
                ServletUriComponentsBuilder.fromCurrentContextPath().build().toUriString();
        ExportService.ExportJobResponse view = exportService.createExport(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), baseUrl, idempotencyKey, body);
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(view);
    }

    /**
     * Without signature parameters this returns the job with a short-lived signed download link.
     * With signature parameters it serves the CSV bytes after checking the signature and expiry.
     */
    @GetMapping("/{id}")
    public ResponseEntity<?> get(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @PathVariable("id") UUID id,
            @RequestParam(value = "org", required = false) String org,
            @RequestParam(value = "expires", required = false) String expires,
            @RequestParam(value = "signature", required = false) String signature) {
        if (signature != null || expires != null || org != null) {
            ExportService.SignedFile file = exportService.serveSigned(id, org, expires, signature);
            ContentDisposition disposition = ContentDisposition.attachment()
                    .filename(file.fileName(), StandardCharsets.UTF_8)
                    .build();
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType("text/csv; charset=UTF-8"))
                    .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                    .header("X-Content-Type-Options", "nosniff")
                    .header(HttpHeaders.CACHE_CONTROL, "no-store")
                    .contentLength(file.content().length)
                    .body(file.content());
        }
        Jwt jwt = decode(authHeader);
        String baseUrl =
                ServletUriComponentsBuilder.fromCurrentContextPath().build().toUriString();
        return ResponseEntity.ok(
                exportService.getExport(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, baseUrl));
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
