package com.example.crm.pipeline;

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
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1")
public class ConfigController {

    private final ConfigService configService;
    private final JwtService jwtService;

    public ConfigController(ConfigService configService, JwtService jwtService) {
        this.configService = configService;
        this.jwtService = jwtService;
    }

    // ---------------------------------------------------------------- stages

    @GetMapping("/stages")
    public List<ConfigService.StageView> listStages(
            @RequestHeader("Authorization") String authHeader,
            @RequestParam(defaultValue = "false") boolean includeDisabled) {
        Jwt jwt = decode(authHeader);
        return configService.listStages(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), includeDisabled);
    }

    @PostMapping("/stages")
    public ResponseEntity<ConfigService.StageView> createStage(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ConfigService.StageView view =
                configService.createStage(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PutMapping("/stages/order")
    public List<ConfigService.StageView> reorderStages(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.reorderStages(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), body);
    }

    @PatchMapping("/stages/{id}")
    public ConfigService.StageView updateStage(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.updateStage(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id, body);
    }

    @DeleteMapping("/stages/{id}")
    public ResponseEntity<Void> deleteStage(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        configService.deleteStage(jwtService.getOrgId(jwt), jwtService.getUserId(jwt), id);
        return ResponseEntity.noContent().build();
    }

    // --------------------------------------------------------------- sources

    @GetMapping("/sources")
    public List<ConfigService.NamedItem> listSources(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return configService.listNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.SOURCES);
    }

    @PostMapping("/sources")
    public ResponseEntity<ConfigService.NamedItem> createSource(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ConfigService.NamedItem view = configService.createNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.SOURCES, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/sources/{id}")
    public ConfigService.NamedItem updateSource(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.updateNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.SOURCES, id, body);
    }

    @DeleteMapping("/sources/{id}")
    public ResponseEntity<Void> deleteSource(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        configService.deleteNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.SOURCES, id);
        return ResponseEntity.noContent().build();
    }

    // ----------------------------------------------------------- lost reasons

    @GetMapping("/lost-reasons")
    public List<ConfigService.NamedItem> listLostReasons(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return configService.listNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.LOST_REASONS);
    }

    @PostMapping("/lost-reasons")
    public ResponseEntity<ConfigService.NamedItem> createLostReason(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ConfigService.NamedItem view = configService.createNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.LOST_REASONS, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/lost-reasons/{id}")
    public ConfigService.NamedItem updateLostReason(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.updateNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.LOST_REASONS, id, body);
    }

    @DeleteMapping("/lost-reasons/{id}")
    public ResponseEntity<Void> deleteLostReason(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        configService.deleteNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.LOST_REASONS, id);
        return ResponseEntity.noContent().build();
    }

    // ------------------------------------------------------------------ tags

    @GetMapping("/tags")
    public List<ConfigService.NamedItem> listTags(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return configService.listNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.TAGS);
    }

    @PostMapping("/tags")
    public ResponseEntity<ConfigService.NamedItem> createTag(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ConfigService.NamedItem view = configService.createNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.TAGS, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/tags/{id}")
    public ConfigService.NamedItem updateTag(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.updateNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.TAGS, id, body);
    }

    @DeleteMapping("/tags/{id}")
    public ResponseEntity<Void> deleteTag(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        configService.deleteNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.TAGS, id);
        return ResponseEntity.noContent().build();
    }

    // -------------------------------------------------------- property types

    @GetMapping("/property-types")
    public List<ConfigService.NamedItem> listPropertyTypes(@RequestHeader("Authorization") String authHeader) {
        Jwt jwt = decode(authHeader);
        return configService.listNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.PROPERTY_TYPES);
    }

    @PostMapping("/property-types")
    public ResponseEntity<ConfigService.NamedItem> createPropertyType(
            @RequestHeader("Authorization") String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        ConfigService.NamedItem view = configService.createNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.PROPERTY_TYPES, body);
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/property-types/{id}")
    public ConfigService.NamedItem updatePropertyType(
            @RequestHeader("Authorization") String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        Jwt jwt = decode(authHeader);
        return configService.updateNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.PROPERTY_TYPES, id, body);
    }

    @DeleteMapping("/property-types/{id}")
    public ResponseEntity<Void> deletePropertyType(
            @RequestHeader("Authorization") String authHeader, @PathVariable("id") UUID id) {
        Jwt jwt = decode(authHeader);
        configService.deleteNamed(
                jwtService.getOrgId(jwt), jwtService.getUserId(jwt), ConfigService.NamedList.PROPERTY_TYPES, id);
        return ResponseEntity.noContent().build();
    }

    private Jwt decode(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            return jwtService.decodeToken(authHeader.substring("Bearer ".length()));
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }
}
