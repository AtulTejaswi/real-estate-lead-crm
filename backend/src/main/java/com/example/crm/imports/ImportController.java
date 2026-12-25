package com.example.crm.imports;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.io.IOException;
import java.util.Map;
import java.util.UUID;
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
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

/** LEAD-06: CSV import wizard endpoints (Admin only). */
@RestController
@RequestMapping("/api/v1/imports")
public class ImportController {

    private final ImportService importService;
    private final JwtService jwtService;

    public ImportController(ImportService importService, JwtService jwtService) {
        this.importService = importService;
        this.jwtService = jwtService;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<ImportService.ImportJobResponse> upload(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestPart(value = "file", required = false) MultipartFile file)
            throws IOException {
        Jwt jwt = decode(authHeader);
        if (file == null) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "file is required.");
        }
        ImportService.ImportJobResponse view = importService.createImport(
                jwtService.getOrgId(jwt),
                jwtService.getUserId(jwt),
                idempotencyKey,
                file.getOriginalFilename(),
                file.getBytes());
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @GetMapping("/{id}")
    public ImportService.ImportJobResponse get(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        return importService.getImport(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
    }

    @PostMapping("/{id}/mapping")
    public ImportService.ImportJobResponse setMapping(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return importService.setMapping(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
    }

    @PostMapping("/{id}/validate")
    public ImportService.ImportValidateResponse validate(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        return importService.validate(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
    }

    @PostMapping("/{id}/commit")
    public ResponseEntity<ImportService.ImportJobResponse> commit(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ImportService.ImportJobResponse view =
                importService.commit(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, idempotencyKey, body);
        return ResponseEntity.status(HttpStatus.ACCEPTED).body(view);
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
