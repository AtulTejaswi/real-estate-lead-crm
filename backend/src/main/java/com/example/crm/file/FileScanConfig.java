package com.example.crm.file;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class FileScanConfig {

    @Bean
    @ConditionalOnProperty(name = "crm.files.scanner", havingValue = "clamav", matchIfMissing = true)
    public MalwareScanner clamAvMalwareScanner(
            @Value("${crm.files.clamav.host:localhost}") String host,
            @Value("${crm.files.clamav.port:3310}") int port,
            @Value("${crm.files.clamav.timeout-ms:5000}") int timeoutMs) {
        return new ClamAvScanner(host, port, timeoutMs);
    }

    @Bean
    @ConditionalOnProperty(name = "crm.files.scanner", havingValue = "stub")
    public MalwareScanner stubMalwareScanner() {
        return new StubMalwareScanner();
    }
}
