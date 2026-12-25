package com.example.crm.file;

import java.io.ByteArrayOutputStream;
import java.io.DataOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.net.Socket;
import java.nio.charset.StandardCharsets;

/**
 * ClamAV adapter using the clamd INSTREAM protocol (FILE-01). It talks to the separate ClamAV
 * service over the private network and fails closed (FAILED) when the scanner cannot be reached.
 */
public class ClamAvScanner implements MalwareScanner {

    private static final int MAX_RESPONSE_BYTES = 4096;

    private final String host;
    private final int port;
    private final int timeoutMs;

    public ClamAvScanner(String host, int port, int timeoutMs) {
        this.host = host;
        this.port = port;
        this.timeoutMs = timeoutMs;
    }

    @Override
    public Result scan(byte[] content) {
        try (Socket socket = new Socket()) {
            socket.connect(new InetSocketAddress(host, port), timeoutMs);
            socket.setSoTimeout(timeoutMs);
            OutputStream out = socket.getOutputStream();
            out.write("zINSTREAM\0".getBytes(StandardCharsets.US_ASCII));
            DataOutputStream data = new DataOutputStream(out);
            int offset = 0;
            while (offset < content.length) {
                int chunk = Math.min(64 * 1024, content.length - offset);
                data.writeInt(chunk);
                data.write(content, offset, chunk);
                offset += chunk;
            }
            data.writeInt(0);
            data.flush();
            String response = readResponse(socket.getInputStream());
            return parse(response);
        } catch (IOException e) {
            return Result.FAILED;
        }
    }

    static Result parse(String response) {
        if (response == null || response.isBlank()) {
            return Result.FAILED;
        }
        String trimmed = response.strip();
        trimmed = trimmed.replaceAll("\0$", "");
        if (trimmed.endsWith("OK")) {
            return Result.CLEAN;
        }
        if (trimmed.endsWith("FOUND")) {
            return Result.INFECTED;
        }
        return Result.FAILED;
    }

    private static String readResponse(InputStream in) throws IOException {
        ByteArrayOutputStream buffer = new ByteArrayOutputStream();
        int value;
        while ((value = in.read()) != -1) {
            if (value == 0) {
                break;
            }
            if (buffer.size() >= MAX_RESPONSE_BYTES) {
                break;
            }
            buffer.write(value);
        }
        return buffer.toString(StandardCharsets.UTF_8);
    }
}
