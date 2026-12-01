package com.sewlect.common.openapi.support;

import com.fasterxml.jackson.databind.type.TypeFactory;
import io.swagger.v3.core.converter.AnnotatedType;
import io.swagger.v3.core.converter.ModelConverter;
import io.swagger.v3.core.converter.ModelConverterContext;
import io.swagger.v3.oas.models.media.JsonSchema;
import io.swagger.v3.oas.models.media.Schema;
import org.jspecify.annotations.NullMarked;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.lang.reflect.RecordComponent;
import java.util.ArrayList;
import java.util.Iterator;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Component
public class NullMarkedResponseModelConverter implements ModelConverter {

    private static final String REQUEST_SUFFIX = "Request";
    private static final String NULL_TYPE = "null";

    @Override
    public Schema resolve(AnnotatedType type, ModelConverterContext context, Iterator<ModelConverter> chain) {
        if (!chain.hasNext()) {
            return null;
        }
        Schema resolved = chain.next().resolve(type, context, chain);
        Class<?> rawClass = TypeFactory.defaultInstance().constructType(type.getType()).getRawClass();
        if (resolved == null || !isNullMarkedResponse(rawClass)) {
            return resolved;
        }
        Schema model = resolved.get$ref() == null ? resolved : context.getDefinedModels().get(refName(resolved));
        if (model != null && model.getProperties() != null) {
            applyNullness(rawClass, model);
        }
        return resolved;
    }

    private boolean isNullMarkedResponse(Class<?> rawClass) {
        return rawClass.isRecord()
                && rawClass.getPackage() != null
                && rawClass.getPackage().isAnnotationPresent(NullMarked.class)
                && !rawClass.getSimpleName().endsWith(REQUEST_SUFFIX);
    }

    private void applyNullness(Class<?> recordClass, Schema<?> model) {
        Map<String, Schema> properties = model.getProperties();
        for (RecordComponent component : recordClass.getRecordComponents()) {
            String name = component.getName();
            Schema property = properties.get(name);
            if (property == null) {
                continue;
            }
            if (component.getAnnotatedType().isAnnotationPresent(Nullable.class)) {
                properties.put(name, nullable(property));
            } else if (model.getRequired() == null || !model.getRequired().contains(name)) {
                model.addRequiredItem(name);
            }
        }
    }

    private Schema nullable(Schema property) {
        if (property.get$ref() == null && property.getTypes() != null) {
            Set<String> types = new LinkedHashSet<>(property.getTypes());
            types.add(NULL_TYPE);
            property.setTypes(types);
            if (property.getEnum() != null && !property.getEnum().contains(null)) {
                List<Object> values = new ArrayList<>(property.getEnum());
                values.add(null);
                property.setEnum(values);
            }
            return property;
        }
        if (property.getAnyOf() != null) {
            return property;
        }
        return new JsonSchema().anyOf(List.of(property, new JsonSchema().types(Set.of(NULL_TYPE))));
    }

    private String refName(Schema schema) {
        String ref = schema.get$ref();
        return ref.substring(ref.lastIndexOf('/') + 1);
    }
}
