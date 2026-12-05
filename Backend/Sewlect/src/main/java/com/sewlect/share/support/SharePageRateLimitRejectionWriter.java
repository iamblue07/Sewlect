package com.sewlect.share.support;

import com.sewlect.common.security.support.PageRateLimitRejectionWriter;
import com.sewlect.share.enums.SharePageError;
import jakarta.servlet.http.HttpServletResponse;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Component;

import java.io.IOException;

@Component
@AllArgsConstructor
public class SharePageRateLimitRejectionWriter implements PageRateLimitRejectionWriter {

    private final SharePageRenderer renderer;

    @Override
    public void write(HttpServletResponse response) throws IOException {
        SharePageError error = SharePageError.TOO_MANY_REQUESTS;
        String body = renderer.error(error);
        response.setStatus(error.getStatus().value());
        SharePageHeaders.forError()
                .forEach((name, values) -> values.forEach(value -> response.addHeader(name, value)));
        response.getWriter().write(body);
    }
}
