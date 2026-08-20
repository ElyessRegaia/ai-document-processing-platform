package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.exception.AiServiceException;
import com.adwya.adwya_backend.service.DocumentAnalysisService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.core.io.ByteArrayResource;
import org.springframework.http.MediaType;
import org.springframework.http.client.MultipartBodyBuilder;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.multipart.MultipartFile;
import tools.jackson.databind.JsonNode;

import java.io.IOException;
import java.util.List;
import java.util.Locale;

@Service
public class DocumentAnalysisServiceImpl implements DocumentAnalysisService {

    private final RestClient aiServiceRestClient;

    public DocumentAnalysisServiceImpl(
            @Qualifier("aiServiceRestClient") RestClient aiServiceRestClient) {
        this.aiServiceRestClient = aiServiceRestClient;
    }

    @Override
    public JsonNode analyze(List<MultipartFile> documents) {
        MultipartBodyBuilder multipartBody = new MultipartBodyBuilder();

        try {
            for (MultipartFile document : documents) {
                multipartBody
                        .part("documents", asResource(document))
                        .contentType(mediaTypeFor(document.getOriginalFilename()));
            }

            return aiServiceRestClient
                    .post()
                    .uri("/api/analyze")
                    .contentType(MediaType.MULTIPART_FORM_DATA)
                    .body(multipartBody.build())
                    .retrieve()
                    .body(JsonNode.class);
        } catch (IOException error) {
            throw new AiServiceException(
                    "Impossible de lire le document envoyé",
                    error
            );
        } catch (RestClientException error) {
            throw new AiServiceException(
                    "Le service IA documentaire est indisponible ou a rejeté la requête",
                    error
            );
        }
    }

    @Override
    public JsonNode analyze(String filename, byte[] content) {
        MultipartBodyBuilder multipartBody = new MultipartBodyBuilder();
        ByteArrayResource resource = new ByteArrayResource(content) {
            @Override
            public String getFilename() {
                return filename;
            }
        };

        multipartBody
                .part("documents", resource)
                .contentType(mediaTypeFor(filename));

        try {
            return aiServiceRestClient
                    .post()
                    .uri("/api/analyze")
                    .contentType(MediaType.MULTIPART_FORM_DATA)
                    .body(multipartBody.build())
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw new AiServiceException(
                    "Le service IA documentaire est indisponible ou a rejeté la requête",
                    error
            );
        }
    }

    @Override
    public JsonNode extractText(String filename, byte[] content) {
        MultipartBodyBuilder multipartBody = new MultipartBodyBuilder();
        ByteArrayResource resource = new ByteArrayResource(content) {
            @Override
            public String getFilename() {
                return filename;
            }
        };

        multipartBody
                .part("document", resource)
                .contentType(mediaTypeFor(filename));

        try {
            return aiServiceRestClient
                    .post()
                    .uri("/api/extract-text")
                    .contentType(MediaType.MULTIPART_FORM_DATA)
                    .body(multipartBody.build())
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw new AiServiceException(
                    "Le texte du document n'a pas pu être extrait",
                    error
            );
        }
    }

    private ByteArrayResource asResource(MultipartFile document)
            throws IOException {
        String originalFilename = document.getOriginalFilename();

        return new ByteArrayResource(document.getBytes()) {
            @Override
            public String getFilename() {
                return originalFilename != null
                        ? originalFilename
                        : "document.docx";
            }
        };
    }

    private MediaType mediaTypeFor(String filename) {
        String normalized = filename == null
                ? ""
                : filename.toLowerCase(Locale.ROOT);
        if (normalized.endsWith(".pdf")) {
            return MediaType.APPLICATION_PDF;
        }
        if (normalized.endsWith(".png")) {
            return MediaType.IMAGE_PNG;
        }
        if (normalized.endsWith(".jpg") || normalized.endsWith(".jpeg")) {
            return MediaType.IMAGE_JPEG;
        }
        if (normalized.endsWith(".docx")) {
            return MediaType.parseMediaType(
                    "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            );
        }
        return MediaType.APPLICATION_OCTET_STREAM;
    }
}
