package com.example.crm.file;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.ByteArrayOutputStream;
import java.io.DataInputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.ServerSocket;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import org.junit.jupiter.api.Test;

/** Unit gate for the clamd INSTREAM protocol adapter (FILE-01). */
class ClamAvScannerTest {

    @Test
    void sendsInstreamFramingAndMapsCleanResponse() throws Exception {
        byte[] content = "hello clamav".getBytes(StandardCharsets.UTF_8);
        try (ServerSocket server = new ServerSocket(0)) {
            ByteArrayOutputStream received = new ByteArrayOutputStream();
            Thread responder = new Thread(() -> {
                try (Socket socket = server.accept()) {
                    InputStream in = socket.getInputStream();
                    byte[] command = new byte["zINSTREAM\0".length()];
                    readFully(in, command);
                    received.writeBytes(command);
                    DataInputStream data = new DataInputStream(in);
                    while (true) {
                        int length = data.readInt();
                        if (length == 0) {
                            break;
                        }
                        byte[] chunk = new byte[length];
                        readFully(in, chunk);
                        received.writeBytes(chunk);
                    }
                    OutputStream out = socket.getOutputStream();
                    out.write("stream: OK\0".getBytes(StandardCharsets.US_ASCII));
                    out.flush();
                } catch (Exception ignored) {
                    // The test asserts on the scanner result.
                }
            });
            responder.start();
            ClamAvScanner scanner = new ClamAvScanner("127.0.0.1", server.getLocalPort(), 5000);
            assertThat(scanner.scan(content)).isEqualTo(MalwareScanner.Result.CLEAN);
            responder.join(5000);
            String sent = received.toString(StandardCharsets.US_ASCII);
            assertThat(sent).startsWith("zINSTREAM\0").contains("hello clamav");
        }
    }

    @Test
    void mapsFoundAndUnknownResponsesAndFailsClosed() throws Exception {
        assertThat(ClamAvScanner.parse("stream: Eicar-Test-Signature FOUND\0"))
                .isEqualTo(MalwareScanner.Result.INFECTED);
        assertThat(ClamAvScanner.parse("stream: OK\0")).isEqualTo(MalwareScanner.Result.CLEAN);
        assertThat(ClamAvScanner.parse("stream: UNKNOWN\0")).isEqualTo(MalwareScanner.Result.FAILED);
        assertThat(ClamAvScanner.parse("")).isEqualTo(MalwareScanner.Result.FAILED);

        try (ServerSocket server = new ServerSocket(0)) {
            int port = server.getLocalPort();
            ClamAvScanner scanner = new ClamAvScanner("127.0.0.1", port, 500);
            Thread responder = new Thread(() -> {
                try (Socket socket = server.accept()) {
                    InputStream in = socket.getInputStream();
                    DataInputStream data = new DataInputStream(in);
                    byte[] command = new byte["zINSTREAM\0".length()];
                    readFully(in, command);
                    while (true) {
                        int length = data.readInt();
                        if (length == 0) {
                            break;
                        }
                        byte[] chunk = new byte[length];
                        readFully(in, chunk);
                    }
                    OutputStream out = socket.getOutputStream();
                    out.write("stream: UNKNOWN\0".getBytes(StandardCharsets.US_ASCII));
                    out.flush();
                } catch (Exception ignored) {
                    // The test asserts on the scanner result.
                }
            });
            responder.start();
            assertThat(scanner.scan(new byte[] {1, 2, 3})).isEqualTo(MalwareScanner.Result.FAILED);
            responder.join(5000);
        }

        // No scanner listening: fail closed instead of allowing the file.
        int unusedPort;
        try (ServerSocket probe = new ServerSocket(0)) {
            unusedPort = probe.getLocalPort();
        }
        ClamAvScanner offline = new ClamAvScanner("127.0.0.1", unusedPort, 300);
        assertThat(offline.scan(new byte[] {1, 2, 3})).isEqualTo(MalwareScanner.Result.FAILED);
    }

    private static void readFully(InputStream in, byte[] buffer) throws Exception {
        int offset = 0;
        while (offset < buffer.length) {
            int read = in.read(buffer, offset, buffer.length - offset);
            if (read < 0) {
                throw new java.io.EOFException();
            }
            offset += read;
        }
    }
}
