package com.example.crm.appconfig;

import java.util.HashMap;
import java.util.Map;
import org.springframework.boot.context.properties.ConfigurationProperties;

/** Version gate and support details for clients (SET-07, SET-08). Configured with crm.app-config. */
@ConfigurationProperties(prefix = "crm.app-config")
public class AppConfigProperties {

    private String updateMessage;
    private String helpUrl;
    private String supportContact;
    private Map<String, Platform> platforms = new HashMap<>();

    public String getUpdateMessage() {
        return updateMessage;
    }

    public void setUpdateMessage(String updateMessage) {
        this.updateMessage = updateMessage;
    }

    public String getHelpUrl() {
        return helpUrl;
    }

    public void setHelpUrl(String helpUrl) {
        this.helpUrl = helpUrl;
    }

    public String getSupportContact() {
        return supportContact;
    }

    public void setSupportContact(String supportContact) {
        this.supportContact = supportContact;
    }

    public Map<String, Platform> getPlatforms() {
        return platforms;
    }

    public void setPlatforms(Map<String, Platform> platforms) {
        this.platforms = platforms;
    }

    public static class Platform {

        private String minimumSupportedVersion;
        private String latestVersion;

        public String getMinimumSupportedVersion() {
            return minimumSupportedVersion;
        }

        public void setMinimumSupportedVersion(String minimumSupportedVersion) {
            this.minimumSupportedVersion = minimumSupportedVersion;
        }

        public String getLatestVersion() {
            return latestVersion;
        }

        public void setLatestVersion(String latestVersion) {
            this.latestVersion = latestVersion;
        }
    }
}
