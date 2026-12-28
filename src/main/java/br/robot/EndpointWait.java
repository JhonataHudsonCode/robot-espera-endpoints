package br.robot;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.openqa.selenium.JavascriptExecutor;

/** Robot library. The caller owns the browser and performs the click. */
public final class EndpointWait {
    private static final Pattern TIME = Pattern.compile("([0-9]+(?:[.][0-9]+)?)(ms|s|m)?");
    private static final String READ = "return window.__rfEsperaApi?.ler() || 'ERRO | Monitor perdido. Verifique a página ou frame.';";

    public long validarEspera(String timeout) {
        Matcher m = TIME.matcher(timeout.trim());
        if (!m.matches()) throw new IllegalArgumentException("Timeout inválido.");
        double value = Double.parseDouble(m.group(1));
        double ms = value * ("ms".equals(m.group(2)) ? 1 : "m".equals(m.group(2)) ? 60000 : 1000);
        if (ms < 1 || ms > Long.MAX_VALUE / 1000000L)
            throw new IllegalArgumentException("Timeout inválido.");
        return Math.round(ms);
    }

    public String instalarMonitor(JavascriptExecutor driver, String... routes) throws IOException {
        if (routes.length == 0) throw new IllegalArgumentException("Informe pelo menos um endpoint.");
        try (InputStream stream = EndpointWait.class.getResourceAsStream("/commons/monitor.js")) {
            if (stream == null) throw new IOException("commons/monitor.js ausente no classpath.");
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[4096];
            int n;
            while ((n = stream.read(buffer)) != -1) {
                out.write(buffer, 0, n);
            }
            String script = new String(out.toByteArray(), StandardCharsets.UTF_8);
            return (String) driver.executeScript(script, Arrays.asList(routes));
        }
    }

    public String aguardarRespostas(JavascriptExecutor driver, long milliseconds) throws InterruptedException {
        long start = System.nanoTime();
        while (true) {
            String result;
            try {
                result = (String) driver.executeScript(READ);
            } catch (RuntimeException e) {
                return "ERRO | Falha no WebDriver (" + e.getClass().getSimpleName() + ")";
            }
            if (result == null) return "ERRO | Monitor perdido.";
            if (!result.startsWith("AGUARDANDO | ")) return result;
            long left = milliseconds - (System.nanoTime() - start) / 1000000;
            if (left <= 0) return "Timeout | " + result.substring("AGUARDANDO | ".length());
            Thread.sleep(Math.min(200, left));
        }
    }

    public void encerrarMonitor(JavascriptExecutor driver) {
        driver.executeScript("window.__rfEsperaApi?.encerrar();");
    }
}
