package com.adwya.adwya_backend.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {

    // Placeholder endpoint - replace with real counts from your repositories.
    @GetMapping("/stats")
    public Map<String, Object> stats() {
        return Map.of(
                "totalEmployees", 0,
                "totalDocuments", 0,
                "scannedToday", 0,
                "ocrSuccessRate", "0%"
        );
    }
}
