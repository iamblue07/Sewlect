package com.sewlect.common.http.support;

import com.sun.net.httpserver.HttpHandler;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.time.Duration;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DownloadRestClientsTest {

    private HttpServer server;

    @BeforeEach
    void setUp() throws IOException {
        server = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        server.setExecutor(Executors.newVirtualThreadPerTaskExecutor());
        server.start();
    }

    @AfterEach
    void tearDown() {
        server.stop(0);
    }

    @Test
    void aRedirect_isNotFollowedAndNoCompressionIsAskedFor() {
        AtomicReference<String> acceptedEncoding = new AtomicReference<>("unset");
        URI uri = serve("/moved", exchange -> {
            acceptedEncoding.set(exchange.getRequestHeaders().getFirst("Accept-Encoding"));
            exchange.getResponseHeaders().add("Location", "/elsewhere");
            exchange.sendResponseHeaders(302, -1);
            exchange.close();
        });

        int status = download(Duration.ofSeconds(10), uri).status();

        assertThat(status).isEqualTo(302);
        assertThat(acceptedEncoding.get()).isNull();
    }

    @Test
    void aBodyThatStalls_failsAtTheResponseTimeout() {
        URI uri = serve("/slow", exchange -> {
            exchange.sendResponseHeaders(200, 8);
            exchange.getResponseBody().write(1);
            exchange.getResponseBody().flush();
            try {
                Thread.sleep(Duration.ofSeconds(5));
            } catch (InterruptedException exception) {
                Thread.currentThread().interrupt();
            }
            exchange.close();
        });
        long startedAt = System.nanoTime();

        assertThatThrownBy(() -> download(Duration.ofMillis(300), uri)).isInstanceOf(RestClientException.class);

        assertThat(Duration.ofNanos(System.nanoTime() - startedAt)).isLessThan(Duration.ofSeconds(4));
    }

    private URI serve(String path, HttpHandler handler) {
        server.createContext(path, handler);
        return URI.create("http://" + server.getAddress().getHostString() + ":" + server.getAddress().getPort() + path);
    }

    private static Response download(Duration responseTimeout, URI uri) {
        RestClient client = DownloadRestClients.create(Duration.ofSeconds(5), responseTimeout);
        return client.get().uri(uri).exchange((request, response) ->
                new Response(response.getStatusCode().value(), response.getBody().readAllBytes()));
    }

    private record Response(int status, byte[] body) {
    }
}
