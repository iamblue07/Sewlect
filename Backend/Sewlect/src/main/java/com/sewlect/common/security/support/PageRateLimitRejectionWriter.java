package com.sewlect.common.security.support;

import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;

public interface PageRateLimitRejectionWriter {

    void write(HttpServletResponse response) throws IOException;
}
