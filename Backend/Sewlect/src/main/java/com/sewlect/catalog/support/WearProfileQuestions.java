package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearProfileSubject;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.ai.domain.DecisionQuestion;
import com.sewlect.common.ai.domain.DecisionRequest;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.GarmentLength;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.PatternLevel;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.Map;

@Component
public class WearProfileQuestions {

    public static final String PRODUCT_STATE = "product";
    public static final int MAX_QUESTIONS = 6;

    private static final String SOURCES = "Using product.description, product.name, product.article_type and "
            + "product.garment_role, ";

    static final Map<Enum<?>, String> CRITERIA = Map.ofEntries(
            Map.entry(Warmth.LIGHT, "The item described is made for warm weather: thin, breathable, short sleeves "
                    + "or sleeveless."),
            Map.entry(Warmth.MEDIUM, "The item described is made for mild weather: a regular weight that is worn "
                    + "most of the year."),
            Map.entry(Warmth.HEAVY, "The item described is made for cold weather: thick, insulated, knitted or "
                    + "lined."),
            Map.entry(Warmth.ANY, "The item described is worn in any weather, such as a bag, a watch, a belt or "
                    + "jewellery."),

            Map.entry(FormalityLevel.ACTIVE, "The item described is made for sport, exercise or athleisure."),
            Map.entry(FormalityLevel.CASUAL, "The item described is relaxed everyday wear."),
            Map.entry(FormalityLevel.SMART, "The item described is polished wear for the office, smart-casual "
                    + "settings or a dinner out."),
            Map.entry(FormalityLevel.FORMAL, "The item described is formal wear for business meetings, ceremonies "
                    + "or black-tie events."),

            Map.entry(Tradition.WESTERN, "The item described is western-style wear."),
            Map.entry(Tradition.ETHNIC, "The item described is traditional South Asian or other cultural wear, "
                    + "such as a kurta, saree, salwar, lehenga or dupatta."),
            Map.entry(Tradition.UNIVERSAL, "The item described fits both western and traditional outfits."),

            Map.entry(PatternLevel.PLAIN, "The item described is a solid colour with no visible pattern."),
            Map.entry(PatternLevel.SUBTLE, "The item described has a quiet pattern or texture, such as thin "
                    + "stripes, small checks or a woven texture."),
            Map.entry(PatternLevel.BOLD, "The item described has a pattern that stands out, such as a large print, "
                    + "florals, graphics or a big logo."),

            Map.entry(LayerType.UNDERLAYER, "The item described is a thin top that can be worn under a shirt, "
                    + "sweater or jacket, such as a t-shirt or a light top."),
            Map.entry(LayerType.COLLARED, "The item described is a shirt or kurta-like top with a collar or a "
                    + "button placket."),
            Map.entry(LayerType.BULKY, "The item described is a thick knit, sweatshirt or hoodie that can only go "
                    + "under an open jacket or coat."),
            Map.entry(LayerType.OPEN, "The item described is a jacket or blazer worn over a top, open or closed, "
                    + "without a hood."),
            Map.entry(LayerType.VEST, "The item described is a sleeveless layer worn over a top, such as a "
                    + "waistcoat or a gilet."),
            Map.entry(LayerType.HOODED, "The item described is a jacket or sweat jacket with a hood."),
            Map.entry(LayerType.COAT, "The item described is a long or heavy coat, such as a parka, a trench coat "
                    + "or an overcoat."),

            Map.entry(GarmentLength.SHORT, "The item described ends above the knee."),
            Map.entry(GarmentLength.KNEE, "The item described ends around the knee."),
            Map.entry(GarmentLength.LONG, "The item described reaches the calf, the ankle or the floor.")
    );

    public DecisionRequest build(WearProfileSubject subject, Collection<WearAttribute> open) {
        if (open.isEmpty() || open.size() > MAX_QUESTIONS) {
            throw new IllegalArgumentException("A wear-profile request asks 1 to " + MAX_QUESTIONS
                    + " questions, not " + open.size());
        }
        Map<String, DecisionQuestion> questions = new LinkedHashMap<>();
        for (WearAttribute attribute : open) {
            Map<String, String> criteria = new LinkedHashMap<>();
            attribute.options(subject.garmentRole()).forEach(option -> criteria.put(option.name(), CRITERIA.get(option)));
            if (criteria.isEmpty()) {
                throw new IllegalArgumentException(attribute.key() + " does not apply to "
                        + subject.garmentRole());
            }
            questions.put(attribute.questionId(), DecisionQuestion.choice(instructions(attribute), criteria));
        }
        return new DecisionRequest(state(subject), questions);
    }

    private String instructions(WearAttribute attribute) {
        return SOURCES + switch (attribute) {
            case WARMTH -> "choose the weather the item described is made for.";
            case FORMALITY_LEVEL -> "choose how formal the item described is.";
            case TRADITION -> "choose the dress tradition the item described belongs to.";
            case PATTERN_LEVEL -> "choose how strongly patterned the item described is.";
            case LAYER_TYPE -> "choose how the item described is layered in an outfit.";
            case GARMENT_LENGTH -> "choose where the item described ends on the leg.";
        };
    }

    private Map<String, Object> state(WearProfileSubject subject) {
        Map<String, Object> values = new LinkedHashMap<>();
        values.put("description", subject.description());
        if (subject.name() != null) {
            values.put("name", subject.name());
        }
        if (subject.articleType() != null) {
            values.put("article_type", subject.articleType());
        }
        values.put("garment_role", subject.garmentRole().name());
        return Map.of(PRODUCT_STATE, values);
    }
}
