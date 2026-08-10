package com.adwya.adwya_backend.service;

import org.springframework.web.multipart.MultipartFile;
import tools.jackson.databind.JsonNode;

import java.util.List;

public interface DocumentAnalysisService {

    JsonNode analyze(List<MultipartFile> documents);

    JsonNode analyze(String filename, byte[] content);

    JsonNode extractText(String filename, byte[] content);
}
