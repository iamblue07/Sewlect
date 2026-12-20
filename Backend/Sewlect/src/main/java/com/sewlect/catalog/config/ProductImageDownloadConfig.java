package com.sewlect.catalog.config;

import com.sewlect.common.http.support.DownloadRestClients;
import com.sewlect.common.properties.HttpClientProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestClient;

@Configuration
@EnableConfigurationProperties(HttpClientProperties.class)
public class ProductImageDownloadConfig {

    @Bean
    public RestClient productImageRestClient(HttpClientProperties properties) {
        return DownloadRestClients.create(properties.connectTimeout(), properties.responseTimeout());
    }
}
