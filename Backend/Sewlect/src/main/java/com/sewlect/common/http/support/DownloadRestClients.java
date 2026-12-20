package com.sewlect.common.http.support;

import org.springframework.boot.http.client.ClientHttpRequestFactoryBuilder;
import org.springframework.boot.http.client.HttpClientSettings;
import org.springframework.boot.http.client.HttpRedirects;
import org.springframework.web.client.RestClient;

import java.time.Duration;

public final class DownloadRestClients {

    private DownloadRestClients() {
    }

    public static RestClient create(Duration connectTimeout, Duration responseTimeout) {
        return RestClient.builder()
                .requestFactory(ClientHttpRequestFactoryBuilder.jdk()
                        .withCustomizer(factory -> factory.enableCompression(false))
                        .build(HttpClientSettings.defaults()
                                .withTimeouts(connectTimeout, responseTimeout)
                                .withRedirects(HttpRedirects.DONT_FOLLOW)))
                .build();
    }
}
