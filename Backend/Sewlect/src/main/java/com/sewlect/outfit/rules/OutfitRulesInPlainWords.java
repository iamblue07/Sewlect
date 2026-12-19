package com.sewlect.outfit.rules;

public final class OutfitRulesInPlainWords {

    public static final String RULES = """
            Outfit rules every outfit follows:
            - Layering: hooded outerwear goes only over a thin top such as a T-shirt, never over a dress or a \
            jumpsuit. A bulky top such as a chunky sweater takes no outerwear, or only an open layer or a coat. No \
            vest over a dress or a jumpsuit. A long draped ethnic piece such as a saree takes no outerwear.
            - Tradition: ethnic and western clothing are not mixed. Ethnic footwear or accessories go only with an \
            ethnic outfit, and outerwear over an ethnic outfit is ethnic too.
            - Pattern: at most one bold pattern per outfit.
            - Warmth: no light summer piece together with a heavy winter piece. Shorts or a short skirt or dress \
            take no heavy piece, and at most a light open layer on top.
            - Formality: all pieces stay within one step of each other on the scale sporty, casual, smart, formal.
            Layering, tradition and pattern always hold. Warmth and formality hold unless the user explicitly asks \
            to mix them.
            """;

    private OutfitRulesInPlainWords() {
    }
}
