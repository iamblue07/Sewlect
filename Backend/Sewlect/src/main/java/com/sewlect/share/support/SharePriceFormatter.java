package com.sewlect.share.support;

import java.math.BigDecimal;
import java.math.RoundingMode;

public final class SharePriceFormatter {

    private static final int FRACTION_DIGITS = 2;

    private SharePriceFormatter() {
    }

    public static String format(BigDecimal amount, String currencySymbol) {
        int scale = amount.stripTrailingZeros().scale() <= 0 ? 0 : FRACTION_DIGITS;
        return currencySymbol + amount.setScale(scale, RoundingMode.HALF_UP).toPlainString();
    }
}
