package com.example.crm.lead;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.time.ZoneId;
import org.junit.jupiter.api.Test;

/** Journey day boundaries are computed in the organisation timezone, not in UTC. */
class LeadJourneyStatusTest {

    private static final ZoneId KOLKATA = ZoneId.of("Asia/Kolkata");
    private static final ZoneId UTC = ZoneId.of("UTC");

    @Test
    void dueTodayIsCurrentInTheOrganisationTimezone() {
        // 23:30 UTC on 11 Jan is already 05:00 on 12 Jan in Kolkata.
        Instant now = Instant.parse("2026-01-11T23:30:00Z");
        Instant due = Instant.parse("2026-01-12T02:00:00Z");
        assertThat(LeadJourneyService.dueState(due, now, KOLKATA))
                .isEqualTo(new LeadJourneyService.DueState("CURRENT", null));
        // The same instant is still 11 Jan in UTC, so there it is upcoming.
        assertThat(LeadJourneyService.dueState(due, now, UTC))
                .isEqualTo(new LeadJourneyService.DueState("UPCOMING", null));
    }

    @Test
    void pastDayIsOverdueWithTheDayCount() {
        Instant now = Instant.parse("2026-01-12T03:00:00Z");
        Instant due = Instant.parse("2026-01-09T18:30:00Z");
        assertThat(LeadJourneyService.dueState(due, now, KOLKATA))
                .isEqualTo(new LeadJourneyService.DueState("OVERDUE", 2));
    }

    @Test
    void futureDayIsUpcoming() {
        Instant now = Instant.parse("2026-01-12T03:00:00Z");
        Instant due = Instant.parse("2026-01-13T03:00:00Z");
        assertThat(LeadJourneyService.dueState(due, now, KOLKATA))
                .isEqualTo(new LeadJourneyService.DueState("UPCOMING", null));
    }

    @Test
    void justAfterLocalMidnightIsCurrentNotOverdue() {
        // 18:31 UTC on 11 Jan is 00:01 on 12 Jan in Kolkata.
        Instant now = Instant.parse("2026-01-11T18:31:00Z");
        Instant due = Instant.parse("2026-01-12T02:00:00Z");
        assertThat(LeadJourneyService.dueState(due, now, KOLKATA))
                .isEqualTo(new LeadJourneyService.DueState("CURRENT", null));
    }
}
