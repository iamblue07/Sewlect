package com.sewlect.common.ai.support;

import com.sewlect.common.ai.enums.PromptName;
import org.jspecify.annotations.Nullable;
import org.springframework.ai.chat.prompt.PromptTemplate;
import org.springframework.ai.template.TemplateRenderer;
import org.springframework.core.io.ClassPathResource;
import org.springframework.stereotype.Component;

import java.io.IOException;
import java.io.UncheckedIOException;
import java.nio.charset.StandardCharsets;
import java.util.EnumMap;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Component
public class PromptTemplates {

    private static final String LOCATION = "prompts/";
    private static final String EXTENSION = ".st";
    private static final String SECTION_MARKER = "== ";
    private static final Pattern PLACEHOLDER = Pattern.compile("\\{([A-Za-z]+)}");
    // Spring AI's StringTemplate renderer rewrites line endings, so placeholders are substituted exactly instead.
    private static final TemplateRenderer EXACT_SUBSTITUTION = PromptTemplates::substitute;

    private final Map<PromptName, String> templates = new EnumMap<>(PromptName.class);
    private final Map<PromptName, Map<String, String>> sections = new EnumMap<>(PromptName.class);

    public PromptTemplates() {
        for (PromptName name : PromptName.values()) {
            String text = read(name);
            templates.put(name, text);
            sections.put(name, parseSections(text));
        }
    }

    public String render(PromptName name) {
        return render(name, Map.of());
    }

    public String render(PromptName name, Map<String, Object> variables) {
        return renderText(templates.get(name), variables);
    }

    public String renderSection(PromptName name, String section) {
        return renderSection(name, section, Map.of());
    }

    public String renderSection(PromptName name, String section, Map<String, Object> variables) {
        String text = sections.get(name).get(section);
        if (text == null) {
            throw new IllegalArgumentException("No section '" + section + "' in prompt " + name.path());
        }
        return renderText(text, variables);
    }

    public boolean hasSection(PromptName name, String section) {
        return sections.get(name).containsKey(section);
    }

    private static String renderText(String text, Map<String, Object> variables) {
        return PromptTemplate.builder().template(text).renderer(EXACT_SUBSTITUTION).build().render(variables);
    }

    private static String substitute(String template, Map<String, ? extends @Nullable Object> variables) {
        Matcher matcher = PLACEHOLDER.matcher(template);
        StringBuilder rendered = new StringBuilder();
        while (matcher.find()) {
            String variable = matcher.group(1);
            if (!variables.containsKey(variable)) {
                throw new IllegalArgumentException("No value for prompt variable '" + variable + "'");
            }
            matcher.appendReplacement(rendered, Matcher.quoteReplacement(String.valueOf(variables.get(variable))));
        }
        matcher.appendTail(rendered);
        return rendered.toString();
    }

    private static String read(PromptName name) {
        ClassPathResource resource = new ClassPathResource(LOCATION + name.path() + EXTENSION);
        try {
            return resource.getContentAsString(StandardCharsets.UTF_8).replace("\r\n", "\n");
        } catch (IOException e) {
            throw new UncheckedIOException("Missing prompt template " + resource.getPath(), e);
        }
    }

    private static Map<String, String> parseSections(String text) {
        Map<String, String> parsed = new LinkedHashMap<>();
        String section = null;
        StringBuilder body = new StringBuilder();
        for (String line : text.split("\n", -1)) {
            if (line.startsWith(SECTION_MARKER)) {
                addSection(parsed, section, body);
                section = line.substring(SECTION_MARKER.length());
                body = new StringBuilder();
            } else {
                body.append(line).append('\n');
            }
        }
        addSection(parsed, section, body);
        return parsed;
    }

    private static void addSection(Map<String, String> parsed, @Nullable String section, StringBuilder body) {
        if (section == null) {
            return;
        }
        int end = body.length();
        while (end > 0 && body.charAt(end - 1) == '\n') {
            end--;
        }
        parsed.put(section, body.substring(0, end));
    }
}
