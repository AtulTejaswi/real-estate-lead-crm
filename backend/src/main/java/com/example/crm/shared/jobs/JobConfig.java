package com.example.crm.shared.jobs;

import java.util.concurrent.Executor;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.concurrent.ThreadPoolTaskExecutor;

/**
 * Background worker pool for import and export jobs (LEAD-06, LEAD-07). Jobs are durable rows in
 * the database; a job that is still unfinished at startup is resumed from its last saved row.
 */
@Configuration
public class JobConfig {

    @Bean(name = "crmJobExecutor")
    public Executor crmJobExecutor() {
        ThreadPoolTaskExecutor executor = new ThreadPoolTaskExecutor();
        executor.setCorePoolSize(1);
        executor.setMaxPoolSize(2);
        executor.setQueueCapacity(100);
        executor.setThreadNamePrefix("crm-job-");
        executor.initialize();
        return executor;
    }
}
