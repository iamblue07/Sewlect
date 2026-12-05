package com.sewlect.share.support;

import java.math.BigDecimal;
import java.math.RoundingMode;

public final class SharePriceFormatter {

    private static final String CURRENCY_SYMBOL = "€";
    private static final int FRACTION_DIGITS = 2;

    private SharePriceFormatter() {
    }

    public static String format(BigDecimal amount) {
        int scale = amount.stripTrailingZeros().scale() <= 0 ? 0 : FRACTION_DIGITS;
        return CURRENCY_SYMBOL + amount.setScale(scale, RoundingMode.HALF_UP).toPlainString();
    }
}
