package com.adwya.adwya_backend.config;

import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

import java.time.Duration;

@Configuration
public class AiServiceClientConfig {

    @Bean
    @Qualifier("aiServiceRestClient")
    public RestClient aiServiceRestClient(
            @Value("${adwya.services.ai.base-url}") String baseUrl,
            @Value("${adwya.services.ai.connect-timeout}") Duration connectTimeout,
            @Value("${adwya.services.ai.read-timeout}") Duration readTimeout) {
        SimpleClientHttpRequestFactory requestFactory =
                new SimpleClientHttpRequestFactory();
        requestFactory.setConnectTimeout(connectTimeout);
        requestFactory.setReadTimeout(readTimeout);

        return RestClient.builder()
                .baseUrl(baseUrl)
                .requestFactory(requestFactory)
                .build();
    }
}
