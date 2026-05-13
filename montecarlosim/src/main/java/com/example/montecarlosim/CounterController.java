package com.example.montecarlosim;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;
import java.util.concurrent.atomic.AtomicLong;

@RestController
public class CounterController {

    private final AtomicLong counter = new AtomicLong(0);

    @GetMapping("/api/counter")
    public Map<String, Long> incrementAndGet() {
        return Map.of("count", counter.incrementAndGet());
    }
}
