package com.sewlect.common.job.support;

import com.sewlect.common.job.service.JobHandler;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Component
public class JobHandlerRegistry {

    private final Map<String, JobHandler> handlersByType = new LinkedHashMap<>();

    public JobHandlerRegistry(List<JobHandler> handlers) {
        handlers.stream()
                .sorted(Comparator.comparing(JobHandler::type))
                .forEach(handler -> {
                    if (handlersByType.putIfAbsent(handler.type(), handler) != null) {
                        throw new IllegalStateException("Two job handlers share the type " + handler.type());
                    }
                });
    }

    public Optional<JobHandler> find(String type) {
        return Optional.ofNullable(handlersByType.get(type));
    }

    public JobHandler get(String type) {
        return find(type).orElseThrow(() -> new IllegalStateException("No job handler for type " + type));
    }

    public Collection<JobHandler> all() {
        return handlersByType.values();
    }
}
