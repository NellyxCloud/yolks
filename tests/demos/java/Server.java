import com.sun.net.httpserver.HttpServer;

import java.io.OutputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;

public class Server {
    public static void main(String[] args) throws Exception {
        int port = Integer.parseInt(System.getenv().getOrDefault("PORT", "8080"));
        String name = System.getenv().getOrDefault("SERVICE_NAME", "Nellyx Service");

        String health = String.format(
                "{\"status\":\"ok\",\"runtime\":\"java\",\"version\":\"%s\",\"service\":\"%s\",\"port\":%d}",
                System.getProperty("java.version"), name, port);

        String page = "<!doctype html><html lang=\"es\"><head><meta charset=\"utf-8\"><title>" + name
                + "</title><style>"
                + "body{margin:0;min-height:100vh;display:grid;place-content:center;background:#0f0e0d;"
                + "color:#D8D2C3;font:16px/1.6 ui-sans-serif,system-ui,sans-serif;text-align:center}"
                + "h1{margin:0 0 .5rem;font-size:2rem} strong{color:#d14124}"
                + "code{font-family:ui-monospace,monospace}</style></head>"
                + "<body><h1>" + name + "</h1>"
                + "<p>Java <strong>" + System.getProperty("java.version") + "</strong> · puerto <strong>"
                + port + "</strong></p>"
                + "<p>Demo de <code>tests/demos/java</code>. <a href=\"/health\" style=\"color:#d14124\">/health</a></p>"
                + "</body></html>";

        HttpServer server = HttpServer.create(new InetSocketAddress("0.0.0.0", port), 0);
        server.createContext("/", exchange -> {
            String path = exchange.getRequestURI().getPath();
            boolean isHealth = path.equals("/health") || path.equals("/healthz");
            byte[] body = (isHealth ? health : page).getBytes(StandardCharsets.UTF_8);

            exchange.getResponseHeaders().set("Content-Type",
                    isHealth ? "application/json" : "text/html; charset=utf-8");
            exchange.sendResponseHeaders(200, body.length);

            try (OutputStream out = exchange.getResponseBody()) {
                out.write(body);
            }
        });

        server.start();
        System.out.println("demo java escuchando en :" + port);
    }
}
