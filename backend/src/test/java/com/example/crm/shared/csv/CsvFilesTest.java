package com.example.crm.shared.csv;

import static org.assertj.core.api.Assertions.assertThat;

import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.junit.jupiter.api.Test;

class CsvFilesTest {

    @Test
    void neutralisesFormulaInjection() {
        assertThat(CsvFiles.neutralize("=1+1")).isEqualTo("'=1+1");
        assertThat(CsvFiles.neutralize("+cmd|' /C calc'!A0")).isEqualTo("'+cmd|' /C calc'!A0");
        assertThat(CsvFiles.neutralize("-2+3")).isEqualTo("'-2+3");
        assertThat(CsvFiles.neutralize("@SUM(A1:A2)")).isEqualTo("'@SUM(A1:A2)");
        assertThat(CsvFiles.neutralize("\t=1+1")).isEqualTo("'\t=1+1");
        assertThat(CsvFiles.neutralize("\r=1+1")).isEqualTo("'\r=1+1");
        assertThat(CsvFiles.neutralize("Amit Sharma")).isEqualTo("Amit Sharma");
        assertThat(CsvFiles.neutralize("")).isEqualTo("");
        assertThat(CsvFiles.neutralize(null)).isEqualTo("");
    }

    @Test
    void toCsvNeutralisesCellsAndQuotesThem() {
        String csv = CsvFiles.toCsv(
                List.of("name", "notes"),
                List.of(List.of("=HYPERLINK(\"http://evil.test\")", "a, b"), List.of("Plain", "line1\nline2")));
        assertThat(csv)
                .isEqualTo(
                        "name,notes\r\n\"'=HYPERLINK(\"\"http://evil.test\"\")\",\"a, b\"\r\nPlain,\"line1\nline2\"\r\n");
        List<List<String>> parsed = CsvFiles.parse(csv.getBytes(StandardCharsets.UTF_8));
        assertThat(parsed).hasSize(3);
        assertThat(parsed.get(1).get(0)).isEqualTo("'=HYPERLINK(\"http://evil.test\")");
        assertThat(parsed.get(2).get(1)).isEqualTo("line1\nline2");
    }

    @Test
    void parsesQuotedCommasQuotesAndNewlines() {
        String csv = "name,phone,notes\r\n"
                + "\"Sharma, Amit\",9876543210,\"line1\nline2\"\r\n"
                + "\"Say \"\"hi\"\"\",9000000001,ok\r\n"
                + ",,\r\n";
        List<List<String>> rows = CsvFiles.parse(csv.getBytes(StandardCharsets.UTF_8));
        assertThat(rows).hasSize(4);
        assertThat(rows.get(0)).containsExactly("name", "phone", "notes");
        assertThat(rows.get(1)).containsExactly("Sharma, Amit", "9876543210", "line1\nline2");
        assertThat(rows.get(2)).containsExactly("Say \"hi\"", "9000000001", "ok");
        assertThat(rows.get(3)).containsExactly("", "", "");
    }

    @Test
    void decodesUtf8BomAndUtf16Bom() {
        byte[] utf8Bom = concat(
                new byte[] {(byte) 0xEF, (byte) 0xBB, (byte) 0xBF}, "name\nAsha".getBytes(StandardCharsets.UTF_8));
        assertThat(CsvFiles.decode(utf8Bom)).isEqualTo("name\nAsha");

        byte[] utf16Le = concat(
                new byte[] {(byte) 0xFF, (byte) 0xFE}, "name, phone\nAsha, 1".getBytes(StandardCharsets.UTF_16LE));
        assertThat(CsvFiles.decode(utf16Le)).isEqualTo("name, phone\nAsha, 1");

        byte[] utf16Be =
                concat(new byte[] {(byte) 0xFE, (byte) 0xFF}, "name\nAsha".getBytes(StandardCharsets.UTF_16BE));
        assertThat(CsvFiles.decode(utf16Be)).isEqualTo("name\nAsha");
    }

    @Test
    void fallsBackToWindows1252ForBrokenUtf8() {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        out.writeBytes("name,city\nJos".getBytes(StandardCharsets.ISO_8859_1));
        out.write(0xE9); // é in windows-1252, not valid UTF-8
        out.writeBytes(",M".getBytes(StandardCharsets.ISO_8859_1));
        out.write(0xFC); // ü in windows-1252
        out.writeBytes("nchen\n".getBytes(StandardCharsets.ISO_8859_1));
        byte[] bytes = out.toByteArray();
        String decoded = CsvFiles.decode(bytes);
        assertThat(decoded).contains("José").contains("München");
        List<List<String>> rows = CsvFiles.parse(bytes);
        assertThat(rows).hasSize(2);
        assertThat(rows.get(1)).containsExactly("José", "München");
    }

    private static byte[] concat(byte[] a, byte[] b) {
        byte[] out = new byte[a.length + b.length];
        System.arraycopy(a, 0, out, 0, a.length);
        System.arraycopy(b, 0, out, a.length, b.length);
        return out;
    }
}
