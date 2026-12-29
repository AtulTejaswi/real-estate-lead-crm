package com.example.crm.file;

import static java.nio.charset.StandardCharsets.UTF_8;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Base64;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;

class FileSystemObjectStorageTest {

    private static final String KEY =
            Base64.getEncoder().encodeToString("0123456789abcdef0123456789abcdef".getBytes(UTF_8));
    private static final String OTHER_KEY =
            Base64.getEncoder().encodeToString("abcdef0123456789abcdef0123456789".getBytes(UTF_8));

    @TempDir
    Path tempDir;

    @Test
    void encryptsNewFilesAtRestAndDecryptsThemOnRead() throws Exception {
        FileSystemObjectStorage storage = new FileSystemObjectStorage(tempDir.toString(), KEY, false);
        byte[] content = "private lead document".getBytes(StandardCharsets.UTF_8);

        storage.put("org/attachment", content);

        byte[] onDisk = Files.readAllBytes(tempDir.resolve("org/attachment"));
        assertThat(onDisk).isNotEqualTo(content);
        assertThat(new String(onDisk, StandardCharsets.ISO_8859_1)).doesNotContain("private lead document");
        assertThat(storage.get("org/attachment")).isEqualTo(content);
    }

    @Test
    void supportsLegacyPlaintextOnlyWhenAllowed() throws Exception {
        Path legacy = tempDir.resolve("org/legacy");
        Files.createDirectories(legacy.getParent());
        byte[] content = "legacy bytes".getBytes(StandardCharsets.UTF_8);
        Files.write(legacy, content);

        assertThat(new FileSystemObjectStorage(tempDir.toString(), KEY, true).get("org/legacy"))
                .isEqualTo(content);
        assertThatThrownBy(() -> new FileSystemObjectStorage(tempDir.toString(), KEY, false).get("org/legacy"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("not encrypted");
    }

    @Test
    void refusesWrongKeyTamperingAndInvalidKeys() {
        FileSystemObjectStorage storage = new FileSystemObjectStorage(tempDir.toString(), KEY, false);
        storage.put("org/attachment", "secret".getBytes(StandardCharsets.UTF_8));

        assertThatThrownBy(
                        () -> new FileSystemObjectStorage(tempDir.toString(), OTHER_KEY, false).get("org/attachment"))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("Could not read");
        assertThatThrownBy(() -> new FileSystemObjectStorage(
                        tempDir.toString(), Base64.getEncoder().encodeToString("short".getBytes(UTF_8)), false))
                .isInstanceOf(IllegalStateException.class)
                .hasMessageContaining("32 random bytes");
        assertThatThrownBy(() -> storage.get("../outside")).isInstanceOf(IllegalArgumentException.class);
    }
}
