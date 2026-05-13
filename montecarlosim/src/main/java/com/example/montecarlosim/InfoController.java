package com.example.montecarlosim;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.lang.management.ManagementFactory;
import java.lang.management.MemoryMXBean;
import java.lang.management.MemoryUsage;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
public class InfoController {

    @GetMapping("/api/info")
    public Map<String, Object> info() {
        Runtime runtime = Runtime.getRuntime();
        MemoryMXBean memoryMXBean = ManagementFactory.getMemoryMXBean();
        MemoryUsage heapUsage = memoryMXBean.getHeapMemoryUsage();
        MemoryUsage nonHeapUsage = memoryMXBean.getNonHeapMemoryUsage();

        Map<String, Object> result = new LinkedHashMap<>();
        result.put("heapUsed", formatBytes(heapUsage.getUsed()));
        result.put("heapMax", formatBytes(heapUsage.getMax()));
        result.put("heapFree", formatBytes(runtime.freeMemory()));
        result.put("nonHeapUsed", formatBytes(nonHeapUsage.getUsed()));
        result.put("heapUsedBytes", heapUsage.getUsed());
        result.put("heapMaxBytes", heapUsage.getMax());
        return result;
    }

    private String formatBytes(long bytes) {
        return String.format("%.1f MB", bytes / 1024.0 / 1024.0);
    }
}
