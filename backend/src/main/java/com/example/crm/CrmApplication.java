package com.example.crm;

import java.util.TimeZone;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class CrmApplication {

    public static void main(String[] args) {
        // PostgreSQL 18 rejects legacy JVM zone names such as "Asia/Calcutta" at connect time.
        // The API stores and logs in UTC (plan 5, 7), so fix the JVM zone before any DB connection.
        TimeZone.setDefault(TimeZone.getTimeZone("UTC"));
        SpringApplication.run(CrmApplication.class, args);
    }
}
