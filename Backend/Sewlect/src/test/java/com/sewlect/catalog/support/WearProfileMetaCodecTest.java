package com.sewlect.catalog.support;

import com.sewlect.catalog.domain.WearValue;
import com.sewlect.catalog.enums.WearAttribute;
import com.sewlect.common.taxonomy.enums.FormalityLevel;
import com.sewlect.common.taxonomy.enums.LayerType;
import com.sewlect.common.taxonomy.enums.Tradition;
import com.sewlect.common.taxonomy.enums.Warmth;
import org.junit.jupiter.api.Test;
import tools.jackson.databind.json.JsonMapper;

import java.util.EnumMap;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;

class WearProfileMetaCodecTest {

    private final WearProfileMetaCodec codec = new WearProfileMetaCodec(JsonMapper.builder().build());

    @Test
    void encode_writesTheSourceAndTheJudgeConfidenceInAttributeOrder() {
        Map<WearAttribute, WearValue> values = new EnumMap<>(WearAttribute.class);
        values.put(WearAttribute.LAYER_TYPE, WearValue.judge(LayerType.UNDERLAYER, 0.62));
        values.put(WearAttribute.TRADITION, WearValue.rule(Tradition.WESTERN));
        values.put(WearAttribute.WARMTH, WearValue.keyword(Warmth.LIGHT));
        values.put(WearAttribute.FORMALITY_LEVEL, WearValue.judge(FormalityLevel.SMART, null));

        assertThat(codec.encode(values)).isEqualTo("{\"warmth\":{\"source\":\"KEYWORD\"},"
                + "\"formalityLevel\":{\"source\":\"JUDGE\"},"
                + "\"tradition\":{\"source\":\"RULE\"},"
                + "\"layerType\":{\"source\":\"JUDGE\",\"confidence\":0.62}}");
    }

    @Test
    void encode_nothing_isAnEmptyObject() {
        assertThat(codec.encode(Map.of())).isEqualTo("{}");
    }
}
