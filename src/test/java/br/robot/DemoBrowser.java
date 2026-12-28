package br.robot;

import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Duration;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.openqa.selenium.By;
import org.openqa.selenium.chrome.ChromeDriver;
import org.openqa.selenium.chrome.ChromeOptions;
import org.openqa.selenium.edge.EdgeDriver;
import org.openqa.selenium.edge.EdgeOptions;
import org.openqa.selenium.remote.RemoteWebDriver;
import org.openqa.selenium.support.ui.ExpectedConditions;
import org.openqa.selenium.support.ui.WebDriverWait;

public final class DemoBrowser {
    public static final String ROBOT_LIBRARY_SCOPE = "GLOBAL";
    private RemoteWebDriver driver;
    private HttpServer server;
    private ExecutorService pool;

    public String iniciarServidorLocal() throws IOException {
        server = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        pool = Executors.newCachedThreadPool();
        server.setExecutor(pool);
        server.createContext("/", this::respond);
        server.start();
        return "http://127.0.0.1:" + server.getAddress().getPort();
    }

    private void respond(HttpExchange exchange) throws IOException {
        String path = exchange.getRequestURI().getPath();
        try {
            if (path.equals("/offline")) return;
            if (path.equals("/api/documentos")) Thread.sleep(500);
            if (path.equals("/lento")) Thread.sleep(2000);
            int code = path.equals("/api/documentos") ? 204 :
                exchange.getRequestMethod().equals("POST") ? 201 : 200;
            Matcher status = Pattern.compile("status=([1-5][0-9]{2})")
                .matcher(String.valueOf(exchange.getRequestURI().getQuery()));
            if (status.find()) code = Integer.parseInt(status.group(1));
            boolean page = path.equals("/");
            byte[] body = page ? Files.readAllBytes(Path.of("tests/demo.html"))
                : "Clientes carregados".getBytes(java.nio.charset.StandardCharsets.UTF_8);
            exchange.getResponseHeaders().set("Content-Type", page ? "text/html; charset=utf-8" : "text/plain");
            exchange.getResponseHeaders().set("Cache-Control", "no-store");
            exchange.sendResponseHeaders(code, code == 204 ? -1 : body.length);
            if (code != 204) exchange.getResponseBody().write(body);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        } finally {
            exchange.close();
        }
    }

    public void openBrowser(String url, String browser) {
        if ("chrome".equalsIgnoreCase(browser))
            driver = new ChromeDriver(new ChromeOptions().addArguments("--headless=new"));
        else if ("edge".equalsIgnoreCase(browser))
            driver = new EdgeDriver(new EdgeOptions().addArguments("--headless=new"));
        else throw new IllegalArgumentException("Use edge ou chrome.");
        goTo(url);
    }

    public RemoteWebDriver getWebdriver() { return driver; }
    public Object executeJavascript(String script) { return driver.executeScript(script); }
    public void goTo(String url) { driver.get(url); }
    private By by(String locator) {
        if (!locator.startsWith("id=")) throw new IllegalArgumentException("Use id= na demonstração.");
        return By.id(locator.substring(3));
    }
    public void clickElement(String locator) { driver.findElement(by(locator)).click(); }
    public void selecionarCenario(String name) { driver.executeScript("window.cenario=arguments[0];", name); }
    public boolean monitorLimpo() { return Boolean.TRUE.equals(driver.executeScript("return window.limpo();")); }
    public void elementTextShouldBe(String locator, String expected) {
        if (!expected.equals(driver.findElement(by(locator)).getText()))
            throw new AssertionError("Valor inesperado em " + locator);
    }
    public void waitUntilElementContains(String locator, String text) {
        new WebDriverWait(driver, Duration.ofSeconds(5))
            .until(ExpectedConditions.textToBePresentInElementLocated(by(locator), text));
    }
    public void fecharDemo() {
        try {
            if (driver != null) driver.quit();
        } finally {
            if (server != null) server.stop(0);
            if (pool != null) pool.shutdownNow();
        }
    }
}
