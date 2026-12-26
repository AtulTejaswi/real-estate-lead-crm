package com.example.crm.privacy;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** SET-04: daily retention purge. The cron schedule is set by crm.retention.cron. */
@Component
public class RetentionJob {

    private final RetentionService retentionService;

    public RetentionJob(RetentionService retentionService) {
        this.retentionService = retentionService;
    }

    @Scheduled(cron = "${crm.retention.cron:0 30 2 * * *}", zone = "UTC")
    public void runDaily() {
        retentionService.run();
    }
}
