package br.robot;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Robot library. The caller owns the browser and executes JS via SeleniumLibrary. */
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

    public String montarScriptMonitor(String... routes) throws IOException {
        if (routes.length == 0) throw new IllegalArgumentException("Informe pelo menos um endpoint.");
        System.out.println("[EndpointWait] Classpath raiz: " + EndpointWait.class.getResource("/"));
        System.out.println("[EndpointWait] Resource monitor.js: " + EndpointWait.class.getResource("/commons/monitor.js"));
        try (InputStream stream = EndpointWait.class.getResourceAsStream("/commons/monitor.js")) {
            if (stream == null) throw new IOException("commons/monitor.js ausente no classpath.");
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[4096];
            int n;
            while ((n = stream.read(buffer)) != -1) {
                out.write(buffer, 0, n);
            }
            String script = new String(out.toByteArray(), StandardCharsets.UTF_8);
            return "return (function() {\n" + script + "\n})(" + toJsArray(routes) + ");";
        }
    }

    public String scriptLerMonitor() {
        return READ;
    }

    public long agoraMs() {
        return System.nanoTime() / 1000000L;
    }

    public String proximoPasso(String result, long startMs, long timeoutMs) throws InterruptedException {
        if (result == null) return "ERRO | Monitor perdido.";
        if (!result.startsWith("AGUARDANDO | ")) return result;
        long left = timeoutMs - (agoraMs() - startMs);
        if (left <= 0) return "Timeout | " + result.substring("AGUARDANDO | ".length());
        Thread.sleep(Math.min(200, left));
        return null;
    }

    private static String toJsArray(String... routes) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < routes.length; i++) {
            if (i > 0) sb.append(',');
            sb.append('"')
              .append(routes[i].replace("\\", "\\\\").replace("\"", "\\\""))
              .append('"');
        }
        return sb.append(']').toString();
    }
}
