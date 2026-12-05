package com.sewlect.share.config;

import com.sewlect.share.properties.ShareProperties;
import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.CacheControl;
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import java.time.Duration;

@Configuration
@EnableConfigurationProperties(ShareProperties.class)
public class SharePageConfig implements WebMvcConfigurer {

    private static final Duration ASSET_MAX_AGE = Duration.ofDays(1);

    @Override
    public void addResourceHandlers(ResourceHandlerRegistry registry) {
        registry.addResourceHandler("/share/**")
                .addResourceLocations("classpath:/static/share/")
                .setCacheControl(CacheControl.maxAge(ASSET_MAX_AGE).cachePublic());
    }
}
