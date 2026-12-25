package com.example.crm.savedview;

import com.example.crm.shared.security.JwtService;
import com.example.crm.shared.web.ApiException;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/** LEAD-10: own saved views for list screens. */
@RestController
@RequestMapping("/api/v1/saved-views")
public class SavedViewController {

    private final SavedViewService savedViewService;
    private final JwtService jwtService;

    public SavedViewController(SavedViewService savedViewService, JwtService jwtService) {
        this.savedViewService = savedViewService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public List<SavedViewService.SavedViewResponse> list(
            @RequestHeader("Authorization") String authHeader, @RequestParam(required = false) String resource) {
        Jwt jwt = decode(authHeader);
        return savedViewService.list(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), resource);
    }

    @PostMapping
    public ResponseEntity<SavedViewService.SavedViewResponse> create(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        SavedViewService.SavedViewResponse view =
                savedViewService.create(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/{id}")
    public SavedViewService.SavedViewResponse update(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return savedViewService.update(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        savedViewService.delete(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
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
