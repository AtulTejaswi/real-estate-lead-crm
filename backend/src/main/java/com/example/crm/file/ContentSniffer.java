package com.example.crm.file;

import com.example.crm.shared.web.ApiException;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.Locale;
import org.springframework.http.HttpStatus;

/**
 * FILE-01/FILE-02 file type check by content and image metadata removal. Only images (JPEG, PNG,
 * GIF, WebP), PDF and Office Open XML documents are accepted. JPEG EXIF/IPTC/comment segments and
 * PNG text/EXIF chunks and WebP EXIF/XMP chunks are removed before the bytes are stored.
 */
final class ContentSniffer {

    @SuppressWarnings("ArrayRecordComponent")
    record Sniffed(String contentType, byte[] bytes) {}

    private ContentSniffer() {}

    static Sniffed inspect(String fileName, byte[] data) {
        String lower = fileName == null ? "" : fileName.toLowerCase(Locale.ROOT);
        if (startsWith(data, new byte[] {(byte) 0xFF, (byte) 0xD8, (byte) 0xFF})) {
            return new Sniffed("image/jpeg", stripJpeg(data));
        }
        if (startsWith(data, new byte[] {(byte) 0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A})) {
            return new Sniffed("image/png", stripPng(data));
        }
        if (startsWith(data, "GIF87a".getBytes(StandardCharsets.US_ASCII))
                || startsWith(data, "GIF89a".getBytes(StandardCharsets.US_ASCII))) {
            return new Sniffed("image/gif", data);
        }
        if (data.length >= 12
                && startsWith(data, "RIFF".getBytes(StandardCharsets.US_ASCII))
                && matches(data, 8, "WEBP")) {
            return new Sniffed("image/webp", stripWebp(data));
        }
        if (startsWith(data, "%PDF-".getBytes(StandardCharsets.US_ASCII))) {
            return new Sniffed("application/pdf", data);
        }
        if (startsWith(data, new byte[] {0x50, 0x4B, 0x03, 0x04})) {
            String mime = null;
            if (lower.endsWith(".docx")) {
                mime = "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
            } else if (lower.endsWith(".xlsx")) {
                mime = "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet";
            } else if (lower.endsWith(".pptx")) {
                mime = "application/vnd.openxmlformats-officedocument.presentationml.presentation";
            }
            if (mime != null && contains(data, "[Content_Types].xml".getBytes(StandardCharsets.US_ASCII))) {
                return new Sniffed(mime, data);
            }
        }
        throw invalid("File type is not allowed.");
    }

    private static byte[] stripJpeg(byte[] data) {
        ByteArrayOutputStream out = new ByteArrayOutputStream(data.length);
        out.write(data, 0, 2);
        int pos = 2;
        while (pos < data.length) {
            if (pos + 1 >= data.length || (data[pos] & 0xFF) != 0xFF) {
                out.write(data, pos, data.length - pos);
                break;
            }
            int marker = data[pos + 1] & 0xFF;
            if (marker == 0xFF) {
                pos++;
                continue;
            }
            if (marker == 0xD9) {
                out.write(0xFF);
                out.write(0xD9);
                break;
            }
            if (marker == 0xDA) {
                out.write(data, pos, data.length - pos);
                break;
            }
            if (marker == 0x01 || (marker >= 0xD0 && marker <= 0xD7)) {
                out.write(data, pos, 2);
                pos += 2;
                continue;
            }
            if (pos + 4 > data.length) {
                out.write(data, pos, data.length - pos);
                break;
            }
            int length = ((data[pos + 2] & 0xFF) << 8) | (data[pos + 3] & 0xFF);
            if (length < 2 || pos + 2L + length > data.length) {
                throw invalid("File content is not a valid image.");
            }
            boolean drop = marker == 0xE1 || marker == 0xED || marker == 0xFE;
            if (!drop) {
                out.write(data, pos, 2 + length);
            }
            pos += 2 + length;
        }
        return out.toByteArray();
    }

    private static byte[] stripPng(byte[] data) {
        ByteArrayOutputStream out = new ByteArrayOutputStream(data.length);
        out.write(data, 0, 8);
        int pos = 8;
        while (pos + 8 <= data.length) {
            int length = ((data[pos] & 0xFF) << 24)
                    | ((data[pos + 1] & 0xFF) << 16)
                    | ((data[pos + 2] & 0xFF) << 8)
                    | (data[pos + 3] & 0xFF);
            if (length < 0 || pos + 12L + length > data.length) {
                throw invalid("File content is not a valid image.");
            }
            String type = new String(data, pos + 4, 4, StandardCharsets.US_ASCII);
            boolean drop = type.equals("eXIf") || type.equals("tEXt") || type.equals("iTXt") || type.equals("zTXt");
            if (!drop) {
                out.write(data, pos, 12 + length);
            }
            pos += 12 + length;
            if (type.equals("IEND")) {
                break;
            }
        }
        return out.toByteArray();
    }

    private static byte[] stripWebp(byte[] data) {
        ByteArrayOutputStream body = new ByteArrayOutputStream(data.length);
        body.writeBytes("WEBP".getBytes(StandardCharsets.US_ASCII));
        int pos = 12;
        while (pos + 8 <= data.length) {
            String fourcc = new String(data, pos, 4, StandardCharsets.US_ASCII);
            long size = (data[pos + 4] & 0xFFL)
                    | ((data[pos + 5] & 0xFFL) << 8)
                    | ((data[pos + 6] & 0xFFL) << 16)
                    | ((data[pos + 7] & 0xFFL) << 24);
            if (size > Integer.MAX_VALUE || pos + 8L + size + (size & 1L) > data.length) {
                throw invalid("File content is not a valid image.");
            }
            int total = (int) (8 + size + (size & 1L));
            if (!fourcc.equals("EXIF") && !fourcc.equals("XMP ")) {
                body.write(data, pos, total);
            }
            pos += total;
        }
        byte[] bodyBytes = body.toByteArray();
        ByteArrayOutputStream out = new ByteArrayOutputStream(bodyBytes.length + 8);
        out.writeBytes("RIFF".getBytes(StandardCharsets.US_ASCII));
        int riffSize = bodyBytes.length;
        out.write(riffSize & 0xFF);
        out.write((riffSize >> 8) & 0xFF);
        out.write((riffSize >> 16) & 0xFF);
        out.write((riffSize >> 24) & 0xFF);
        out.writeBytes(bodyBytes);
        return out.toByteArray();
    }

    private static boolean startsWith(byte[] data, byte[] prefix) {
        if (data.length < prefix.length) {
            return false;
        }
        for (int i = 0; i < prefix.length; i++) {
            if (data[i] != prefix[i]) {
                return false;
            }
        }
        return true;
    }

    private static boolean matches(byte[] data, int offset, String text) {
        byte[] expected = text.getBytes(StandardCharsets.US_ASCII);
        if (data.length < offset + expected.length) {
            return false;
        }
        for (int i = 0; i < expected.length; i++) {
            if (data[offset + i] != expected[i]) {
                return false;
            }
        }
        return true;
    }

    private static boolean contains(byte[] data, byte[] needle) {
        outer:
        for (int i = 0; i <= data.length - needle.length; i++) {
            for (int j = 0; j < needle.length; j++) {
                if (data[i + j] != needle[j]) {
                    continue outer;
                }
            }
            return true;
        }
        return false;
    }

    private static ApiException invalid(String detail) {
        return new ApiException(HttpStatus.UNPROCESSABLE_ENTITY, "UNSUPPORTED_FILE_TYPE", detail);
    }
}
