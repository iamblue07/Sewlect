package com.sewlect.admin.support;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.data.redis.connection.RedisConnection;
import org.springframework.data.redis.connection.RedisConnectionFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import java.util.Optional;

@Slf4j
@Component
public class AdminHealthProbe {

    private static final String DATABASE_SIZE_SQL = "SELECT pg_database_size(current_database())";

    private final JdbcTemplate jdbcTemplate;
    private final ObjectProvider<RedisConnectionFactory> redisConnectionFactory;

    public AdminHealthProbe(JdbcTemplate jdbcTemplate, ObjectProvider<RedisConnectionFactory> redisConnectionFactory) {
        this.jdbcTemplate = jdbcTemplate;
        this.redisConnectionFactory = redisConnectionFactory;
    }

    public boolean redisUp() {
        RedisConnectionFactory factory = redisConnectionFactory.getIfAvailable();
        if (factory == null) {
            return false;
        }
        try (RedisConnection connection = factory.getConnection()) {
            return connection.ping() != null;
        } catch (RuntimeException e) {
            log.warn("Redis health check failed: {}", e.getMessage());
            return false;
        }
    }

    public Optional<Long> databaseSizeBytes() {
        try {
            return Optional.ofNullable(jdbcTemplate.queryForObject(DATABASE_SIZE_SQL, Long.class));
        } catch (RuntimeException e) {
            log.warn("Database size check failed: {}", e.getMessage());
            return Optional.empty();
        }
    }
}
