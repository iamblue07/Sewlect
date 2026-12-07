package com.sewlect.common.ai.config;

import com.sewlect.common.ai.properties.CloudflareAiProperties;
import com.sewlect.common.ai.util.TimeoutRequestFactories;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.web.client.RestClient;

@Configuration
@EnableConfigurationProperties(CloudflareAiProperties.class)
public class CloudflareAiConfig {

    public static final String PROVIDER = "cloudflare-ai";

    private final CloudflareAiProperties properties;

    public CloudflareAiConfig(CloudflareAiProperties properties) {
        this.properties = properties;
    }

    @Bean
    public RestClient cloudflareAiRestClient() {
        return RestClient.builder()
                .requestFactory(TimeoutRequestFactories.create(properties.connectTimeout(), properties.readTimeout()))
                .baseUrl(properties.baseUrl())
                .defaultHeader(HttpHeaders.AUTHORIZATION, "Bearer " + properties.apiToken())
                .build();
    }
}
