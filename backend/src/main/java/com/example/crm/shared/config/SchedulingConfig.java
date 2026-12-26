package com.example.crm.shared.config;

import org.springframework.context.annotation.Configuration;
import org.springframework.scheduling.annotation.EnableScheduling;

/** Enables scheduled background jobs such as the daily retention purge (SET-04). */
@Configuration
@EnableScheduling
public class SchedulingConfig {}
