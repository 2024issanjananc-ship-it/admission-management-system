import com.sun.net.httpserver.HttpServer;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.nio.file.Paths;
import java.io.OutputStream;

public class MainServer {
    public static void main(String[] args) throws Exception {
        // This starts a server on http://localhost:8080
        HttpServer server = HttpServer.create(new InetSocketAddress(8080), 0);
        
        // This tells Java to show index.html when you open the site
        server.createContext("/", exchange -> {
            byte[] response = Files.readAllBytes(Paths.get("web/index.html"));
            exchange.sendResponseHeaders(200, response.length);
            OutputStream os = exchange.getResponseBody();
            os.write(response);
            os.close();
        });

        System.out.println("Server started at http://localhost:8080");
        server.start();
    }
}