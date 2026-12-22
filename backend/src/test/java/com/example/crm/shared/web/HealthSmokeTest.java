package com.example.crm.shared.web;

import static org.assertj.core.api.Assertions.assertThat;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("smoke")
class HealthSmokeTest {

    @LocalServerPort
    int port;

    private final HttpClient http = HttpClient.newHttpClient();

    private HttpResponse<String> get(String path, String requestId) throws Exception {
        HttpRequest.Builder builder = HttpRequest.newBuilder(URI.create("http://localhost:" + port + path))
                .GET();
        if (requestId != null) {
            builder.header(TraceIdFilter.HEADER, requestId);
        }
        return http.send(builder.build(), HttpResponse.BodyHandlers.ofString());
    }

    @Test
    void livenessIsUp() throws Exception {
        HttpResponse<String> response = get("/actuator/health/liveness", null);
        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("\"status\":\"UP\"");
    }

    @Test
    void readinessIsUp() throws Exception {
        HttpResponse<String> response = get("/actuator/health/readiness", null);
        assertThat(response.statusCode()).isEqualTo(200);
        assertThat(response.body()).contains("\"status\":\"UP\"");
    }

    @Test
    void unknownRouteReturnsProblemDetails404WithoutInternals() throws Exception {
        HttpResponse<String> response = get("/api/v1/does-not-exist", null);
        assertThat(response.statusCode()).isEqualTo(404);
        assertThat(response.headers().firstValue("Content-Type"))
                .hasValueSatisfying(value -> assertThat(value).startsWith("application/problem+json"));
        String body = response.body();
        assertThat(body)
                .contains("\"code\":\"NOT_FOUND\"")
                .contains("\"traceId\":")
                .contains("\"instance\":\"/api/v1/does-not-exist\"")
                .contains("\"status\":404")
                .doesNotContain("stackTrace")
                .doesNotContain("exception");
        assertThat(response.headers().firstValue(TraceIdFilter.HEADER)).isPresent();
    }

    @Test
    void inboundTraceIdIsKeptAndReturnedInErrorBody() throws Exception {
        String traceId = "local-trace-12345";
        HttpResponse<String> response = get("/api/v1/does-not-exist", traceId);
        assertThat(response.headers().firstValue(TraceIdFilter.HEADER)).contains(traceId);
        assertThat(response.body()).contains("\"traceId\":\"" + traceId + "\"");
    }
}
