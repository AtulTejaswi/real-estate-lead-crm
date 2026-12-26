package com.example.crm.appconfig;

import com.example.crm.shared.web.ApiException;
import java.util.Locale;
import java.util.Set;
import java.util.regex.Pattern;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

/**
 * Phase 9: public app configuration (SET-07, SET-08). No PII. Mobile and web call it at startup to
 * check the minimum supported version and show the support contact and help link.
 */
@RestController
@RequestMapping("/api/v1/app-config")
@EnableConfigurationProperties(AppConfigProperties.class)
public class AppConfigController {

    private static final Set<String> PLATFORMS = Set.of("ANDROID", "IOS", "WEB");
    private static final String DEFAULT_VERSION = "0.1.0";

    private final AppConfigProperties properties;

    public AppConfigController(AppConfigProperties properties) {
        this.properties = properties;
    }

    public record AppConfigResponse(
            String platform,
            String minimumSupportedVersion,
            String latestVersion,
            boolean updateRequired,
            String updateMessage,
            String supportContact,
            String helpUrl) {}

    @GetMapping
    public AppConfigResponse get(
            @RequestParam("platform") String platformRaw,
            @RequestParam(value = "version", required = false) String version) {
        String platform = platformRaw == null ? "" : platformRaw.strip().toUpperCase(Locale.ROOT);
        if (!PLATFORMS.contains(platform)) {
            throw new ApiException(
                    HttpStatus.BAD_REQUEST, "VALIDATION_FAILED", "platform must be ANDROID, IOS or WEB.");
        }
        AppConfigProperties.Platform config = properties.getPlatforms().get(platform);
        String minimum = config == null || isBlank(config.getMinimumSupportedVersion())
                ? DEFAULT_VERSION
                : config.getMinimumSupportedVersion().strip();
        String latest = config == null || isBlank(config.getLatestVersion())
                ? minimum
                : config.getLatestVersion().strip();
        boolean updateRequired = !isBlank(version) && compareVersions(version.strip(), minimum) < 0;
        return new AppConfigResponse(
                platform,
                minimum,
                latest,
                updateRequired,
                updateRequired ? blankToNull(properties.getUpdateMessage()) : null,
                blankToNull(properties.getSupportContact()),
                blankToNull(properties.getHelpUrl()));
    }

    /** Compares dotted numeric versions; a pre-release suffix is ignored. Unparsable parts count as 0. */
    static int compareVersions(String left, String right) {
        int[] a = parse(left);
        int[] b = parse(right);
        for (int i = 0; i < 3; i++) {
            if (a[i] != b[i]) {
                return Integer.compare(a[i], b[i]);
            }
        }
        return 0;
    }

    private static int[] parse(String version) {
        String[] parts = Pattern.compile("[.+-]").split(version, -1);
        int[] numbers = new int[3];
        for (int i = 0; i < 3 && i < parts.length; i++) {
            String digits = parts[i].replaceAll("[^0-9].*$", "");
            if (!digits.isEmpty()) {
                try {
                    numbers[i] = Integer.parseInt(digits);
                } catch (NumberFormatException e) {
                    numbers[i] = 0;
                }
            }
        }
        return numbers;
    }

    private static boolean isBlank(String value) {
        return value == null || value.isBlank();
    }

    private static String blankToNull(String value) {
        return isBlank(value) ? null : value.strip();
    }
}
