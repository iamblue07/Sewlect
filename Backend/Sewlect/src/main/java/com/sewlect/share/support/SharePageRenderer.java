package com.sewlect.share.support;

import com.sewlect.share.domain.SharedOutfitPage;
import com.sewlect.share.enums.SharePageError;
import com.sewlect.share.properties.ShareProperties;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;
import org.thymeleaf.ITemplateEngine;
import org.thymeleaf.context.Context;

import java.util.Locale;

@Component
@AllArgsConstructor
public class SharePageRenderer {

    private final ITemplateEngine templateEngine;
    private final ShareProperties properties;

    public String outfit(SharedOutfitPage page) {
        Context context = context();
        context.setVariable("page", page);
        return templateEngine.process("share/outfit", context);
    }

    public String error(SharePageError error) {
        Context context = context();
        context.setVariable("error", error);
        return templateEngine.process("share/error", context);
    }

    private Context context() {
        Context context = new Context(Locale.ENGLISH);
        context.setVariable("storeUrl", properties.storeUrl().isBlank() ? null : properties.storeUrl().strip());
        return context;
    }
}
