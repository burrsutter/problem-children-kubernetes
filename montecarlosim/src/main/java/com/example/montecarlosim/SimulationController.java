package com.example.montecarlosim;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@RestController
public class SimulationController {

    private static final Logger log = LoggerFactory.getLogger(SimulationController.class);

    private final List<String> simulationResults = new ArrayList<>();

    @PostMapping("/api/runMonteCarloSim")
    public String runMonteCarloSim(@RequestParam(defaultValue = "500000") int iterations) {
        log.info("Starting Monte Carlo simulation with {} iterations", iterations);

        for (int i = 0; i < iterations; i++) {
            simulationResults.add("SIM-" + i + "-" + UUID.randomUUID());
            if (i > 0 && i % 100000 == 0) {
                log.info("Simulation progress: {}/{} iterations complete", i, iterations);
            }
        }

        log.info("Simulation complete. Total results cached: {}", simulationResults.size());

        return "Monte Carlo simulation complete. Iterations: " + iterations
                + ". Total cached results: " + simulationResults.size() + "\n";
    }
}
