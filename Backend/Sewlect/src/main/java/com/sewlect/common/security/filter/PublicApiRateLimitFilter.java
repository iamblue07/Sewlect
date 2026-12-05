package com.sewlect.common.security.filter;

import com.sewlect.common.ratelimit.RateLimiter;
import com.sewlect.common.security.properties.PublicApiRateLimitProperties;
import com.sewlect.common.security.support.PageRateLimitRejectionWriter;
import com.sewlect.common.security.support.RateLimitRejectionWriter;
import com.sewlect.common.security.support.RateLimitSubjectHasher;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

public class PublicApiRateLimitFilter extends OncePerRequestFilter {

    public static final String PUBLIC_PATH_PREFIX = "/api/v1/public/";
    public static final String SHARE_PAGE_PATH_PREFIX = "/o/";
    public static final String IP_OPERATION_KEY = "public-ip";

    private static final String REJECTION_MESSAGE = "Too many requests - try again later";

    private final RateLimiter rateLimiter;
    private final RateLimitSubjectHasher subjectHasher;
    private final PublicApiRateLimitProperties properties;
    private final RateLimitRejectionWriter rejectionWriter;
    private final PageRateLimitRejectionWriter pageRejectionWriter;

    public PublicApiRateLimitFilter(RateLimiter rateLimiter,
                                    RateLimitSubjectHasher subjectHasher,
                                    PublicApiRateLimitProperties properties,
                                    RateLimitRejectionWriter rejectionWriter,
                                    PageRateLimitRejectionWriter pageRejectionWriter) {
        this.rateLimiter = rateLimiter;
        this.subjectHasher = subjectHasher;
        this.properties = properties;
        this.rejectionWriter = rejectionWriter;
        this.pageRejectionWriter = pageRejectionWriter;
    }

    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain)
            throws ServletException, IOException {
        boolean sharePage = request.getRequestURI().startsWith(SHARE_PAGE_PATH_PREFIX);
        if (!sharePage && !request.getRequestURI().startsWith(PUBLIC_PATH_PREFIX)) {
            filterChain.doFilter(request, response);
            return;
        }

        if (!rateLimiter.tryConsume(subjectHasher.hash(request.getRemoteAddr()), IP_OPERATION_KEY,
                properties.perIpLimit(), properties.window())) {
            if (sharePage) {
                pageRejectionWriter.write(response);
            } else {
                rejectionWriter.write(request, response, REJECTION_MESSAGE);
            }
            return;
        }

        filterChain.doFilter(request, response);
    }
}
