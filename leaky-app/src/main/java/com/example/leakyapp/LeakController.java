package com.example.leakyapp;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@RestController
public class LeakController {

    private static final Logger log = LoggerFactory.getLogger(LeakController.class);

    private final List<String> leakedData = new ArrayList<>();

    @PostMapping("/api/leak")
    public String leak(@RequestParam(defaultValue = "500000") int iterations) {
        Runtime rt = Runtime.getRuntime();
        long usedBefore = rt.totalMemory() - rt.freeMemory();
        log.warn("POST /api/leak called with iterations={}", iterations);
        log.warn("Heap BEFORE: used={} MB, max={} MB, free={} MB",
                usedBefore / 1024 / 1024, rt.maxMemory() / 1024 / 1024, rt.freeMemory() / 1024 / 1024);

        for (int i = 0; i < iterations; i++) {
            leakedData.add("LEAK-" + i + "-" + UUID.randomUUID());
            if (i > 0 && i % 100000 == 0) {
                long used = rt.totalMemory() - rt.freeMemory();
                long max = rt.maxMemory();
                int pct = (int) (used * 100 / max);
                log.warn("Allocated {} strings so far — heap {}% full ({} MB / {} MB)",
                        i, pct, used / 1024 / 1024, max / 1024 / 1024);
            }
        }

        long usedAfter = rt.totalMemory() - rt.freeMemory();
        log.warn("Heap AFTER: used={} MB, max={} MB — total retained strings: {}",
                usedAfter / 1024 / 1024, rt.maxMemory() / 1024 / 1024, leakedData.size());

        return "Allocated " + iterations + " strings. Total retained: " + leakedData.size()
                + ". Approximate size: " + (leakedData.size() * 50 / 1024 / 1024) + " MB\n";
    }
}
