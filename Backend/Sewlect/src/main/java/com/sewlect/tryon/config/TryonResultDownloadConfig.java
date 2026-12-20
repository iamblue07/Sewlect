package com.sewlect.tryon.config;

import com.sewlect.common.ai.properties.FashnProperties;
import com.sewlect.common.http.support.DownloadRestClients;
import com.sewlect.common.properties.HttpClientProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.web.client.RestClient;

@Configuration
@EnableConfigurationProperties({HttpClientProperties.class, FashnProperties.class})
public class TryonResultDownloadConfig {

    @Bean
    public RestClient tryonResultRestClient(HttpClientProperties httpClientProperties,
                                            FashnProperties fashnProperties) {
        return DownloadRestClients.create(httpClientProperties.connectTimeout(),
                fashnProperties.resultDownloadTimeout());
    }
}
