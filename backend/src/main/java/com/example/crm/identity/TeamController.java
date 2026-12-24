package com.example.crm.identity;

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
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/teams")
public class TeamController {

    private final TeamService teamService;
    private final UserAdminService userAdminService;
    private final JwtService jwtService;

    public TeamController(TeamService teamService, UserAdminService userAdminService, JwtService jwtService) {
        this.teamService = teamService;
        this.userAdminService = userAdminService;
        this.jwtService = jwtService;
    }

    @GetMapping
    public List<TeamService.TeamView> list(
            @RequestHeader(value = "Authorization", required = false) String authHeader) {
        return teamService.listTeams(actor(authHeader));
    }

    @PostMapping
    public ResponseEntity<TeamService.TeamView> create(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @RequestBody(required = false) Map<String, Object> body) {
        TeamService.TeamView view = teamService.createTeam(actor(authHeader), nameField(body));
        return ResponseEntity.status(HttpStatus.CREATED).body(view);
    }

    @PatchMapping("/{id}")
    public TeamService.TeamView rename(
            @RequestHeader(value = "Authorization", required = false) String authHeader,
            @PathVariable("id") UUID id,
            @RequestBody(required = false) Map<String, Object> body) {
        return teamService.updateTeam(actor(authHeader), id, nameField(body));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @RequestHeader(value = "Authorization", required = false) String authHeader, @PathVariable("id") UUID id) {
        teamService.deleteTeam(actor(authHeader), id);
        return ResponseEntity.noContent().build();
    }

    private UserAdminService.Actor actor(String authHeader) {
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
        try {
            Jwt jwt = jwtService.decodeToken(authHeader.substring("Bearer ".length()));
            return userAdminService.requireActor(jwtService.getUserId(jwt), jwtService.getOrgId(jwt));
        } catch (ApiException e) {
            throw e;
        } catch (Exception e) {
            throw new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Authentication required.");
        }
    }

    private static String nameField(Map<String, Object> body) {
        if (body == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "BAD_REQUEST", "The request body is missing.");
        }
        Object value = body.get("name");
        if (value == null) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name is required.");
        }
        if (!(value instanceof String text)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "name must be a string.");
        }
        return text;
    }
}
