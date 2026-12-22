package com.example.crm.shared.id;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.HashSet;
import java.util.Set;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class UuidsTest {

    @Test
    void generatesVersion7UuidsWithRfcVariant() {
        UUID id = Uuids.v7();
        assertThat(id.version()).isEqualTo(7);
        assertThat(id.variant()).isEqualTo(2);
    }

    @Test
    void encodesCurrentTimeInTheFirst48Bits() {
        long before = System.currentTimeMillis();
        UUID id = Uuids.v7();
        long after = System.currentTimeMillis();
        long timestamp = id.getMostSignificantBits() >>> 16;
        assertThat(timestamp).isBetween(before - 5, after + 5);
    }

    @Test
    void generatesUniqueIds() {
        Set<UUID> ids = new HashSet<>();
        for (int i = 0; i < 1000; i++) {
            ids.add(Uuids.v7());
        }
        assertThat(ids).hasSize(1000);
    }
}
