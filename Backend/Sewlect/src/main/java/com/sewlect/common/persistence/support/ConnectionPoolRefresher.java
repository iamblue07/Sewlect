package com.sewlect.common.persistence.support;

import com.zaxxer.hikari.HikariDataSource;
import lombok.AllArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

import javax.sql.DataSource;

@Slf4j
@Component
@AllArgsConstructor
public class ConnectionPoolRefresher {

    private final DataSource dataSource;

    public void refresh() {
        if (dataSource instanceof HikariDataSource hikari && hikari.getHikariPoolMXBean() != null) {
            hikari.getHikariPoolMXBean().softEvictConnections();
            log.info("Soft-evicted pooled connections after a products schema change");
        }
    }
}
