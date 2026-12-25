package com.example.crm.file;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

@RestController
@RequestMapping("/api/v1/attachments")
public class AttachmentController {

    private final AttachmentService attachmentService;
    private final JwtService jwtService;

    public AttachmentController(AttachmentService attachmentService, JwtService jwtService) {
        this.attachmentService = attachmentService;
        this.jwtService = jwtService;
    }

    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ResponseEntity<AttachmentService.AttachmentView> upload(
            @RequestHeader("Authorization") String authHeader,
            @RequestHeader(value = "Idempotency-Key", required = false) String idempotencyKey,
            @RequestParam("parentType") String parentType,
            @RequestParam("parentId") String parentId,
            @RequestPart("file") MultipartFile file)
            throws IOException {
        if (idempotencyKey == null || idempotencyKey.length() < 16 || idempotencyKey.length() > 80) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST,
                    "VALIDATION_FAILED",
                    "Idempotency-Key is required and must be 16 to 80 characters.");
        }
        Jwt jwt = decode(authHeader);
        UUID parentUuid;
        try {
            parentUuid = UUID.fromString(parentId);
        } catch (IllegalArgumentException e) {
            throw new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "VALIDATION_FAILED", "parentId must be a UUID.");
        }
        AttachmentService.AttachmentView view = attachmentService.upload(
                jwtService.getOrgId(jwt),
                jwtService.getUserId(jwt),
                parentType,
                parentUuid,
                file.getOriginalFilename(),
                file.getBytes(),
                idempotencyKey);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    /**
     * Without signature parameters this returns a short-lived signed download link. When the signed
     * link is opened in a browser, the same path validates the signature and serves the bytes.
     */
    @GetMapping("/{id}/download-url")
    public ResponseEntity<?> downloadUrl(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @PathVariable("id") UUID id,
            @RequestParam(value = "org", required = false) String org,
            @RequestParam(value = "expires", required = false) String expires,
            @RequestParam(value = "signature", required = false) String signature) {
        if (signature != null || expires != null || org != null) {
            AttachmentService.StoredFile file = attachmentService.serveSigned(id, org, expires, signature);
            ContentDisposition disposition = ContentDisposition.attachment()
                    .filename(file.fileName(), StandardCharsets.UTF_8)
                    .build();
            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(file.contentType()))
                    .header(HttpHeaders.CONTENT_DISPOSITION, disposition.toString())
                    .header("X-Content-Type-Options", "nosniff")
                    .header(HttpHeaders.CACHE_CONTROL, "no-store")
                    .contentLength(file.content().length)
                    .body(file.content());
        }
        Jwt jwt = decode(authHeader);
        String baseUrl =
                ServletUriComponentsBuilder.fromCurrentContextPath().build().toUriString();
        AttachmentService.DownloadUrlView view =
                attachmentService.downloadUrl(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, baseUrl);
        return ResponseEntity.ok(view);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        attachmentService.delete(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.noContent().build();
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
