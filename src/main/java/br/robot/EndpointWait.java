package br.robot;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/** Robot library. The caller owns the browser and executes JS via SeleniumLibrary. */
public final class EndpointWait {
    private static final Pattern TIME = Pattern.compile("([0-9]+(?:[.][0-9]+)?)\\s*(ms|s|m)?", Pattern.CASE_INSENSITIVE);
    private static final String READ = "return window.__rfEsperaApi?.ler() || 'ERRO | Monitor perdido. Verifique a página ou frame.';";

    public long validarEspera(String timeout) {
        if (timeout == null) throw new IllegalArgumentException("Timeout inválido: [null]");
        Matcher m = TIME.matcher(timeout.trim());
        if (!m.matches()) throw new IllegalArgumentException("Timeout inválido: [" + timeout + "]");
        double value = Double.parseDouble(m.group(1));
        String unit = m.group(2) == null ? "s" : m.group(2).toLowerCase();
        double ms = value * ("ms".equals(unit) ? 1 : "m".equals(unit) ? 60000 : 1000);
        if (ms < 1 || ms > Long.MAX_VALUE / 1000000L)
            throw new IllegalArgumentException("Timeout inválido: [" + timeout + "]");
        return Math.round(ms);
    }

    public String montarScriptMonitor(String... routes) throws IOException {
        return montarScript(false, routes);
    }

    public String montarScriptMonitorImediato(String... routes) throws IOException {
        return montarScript(true, routes);
    }

    private String montarScript(boolean immediate, String... routes) throws IOException {
        if (routes.length == 0) throw new IllegalArgumentException("Informe pelo menos um endpoint.");
        try (InputStream stream = abrirMonitor()) {
            ByteArrayOutputStream out = new ByteArrayOutputStream();
            byte[] buffer = new byte[4096];
            int n;
            while ((n = stream.read(buffer)) != -1) {
                out.write(buffer, 0, n);
            }
            String script = new String(out.toByteArray(), StandardCharsets.UTF_8);
            return "return (function() {\n" + script + "\n})(" + toJsArray(routes) + ", " + immediate + ");";
        }
    }

    private static InputStream abrirMonitor() throws IOException {
        InputStream stream = EndpointWait.class.getResourceAsStream("/commons/monitor.js");
        if (stream != null) return stream;
        String[] candidatos = {
            "resources/commons/monitor.js",
            "src/main/resources/commons/monitor.js",
            "src/test/resources/commons/monitor.js",
            "commons/monitor.js"
        };
        for (String caminho : candidatos) {
            Path p = Paths.get(caminho);
            if (Files.isRegularFile(p)) return Files.newInputStream(p);
        }
        throw new IOException("commons/monitor.js ausente no classpath e em resources/commons/monitor.js.");
    }

    public String scriptLerMonitor() {
        return READ;
    }

    public String scriptLerPerformance(String... routes) {
        return "return (function(specs) {\n"
            + "  const entries = (window.performance && performance.getEntriesByType) ? performance.getEntriesByType('resource') : [];\n"
            + "  const results = [];\n"
            + "  let anyError = false;\n"
            + "  let allDone = true;\n"
            + "  for (const spec of specs) {\n"
            + "    const m = /^([a-z]+) ([^\\\\\\s?#]+)(?: ([1-5]\\d\\d|\\*|ANY))?$/i.exec(String(spec).trim());\n"
            + "    if (!m) { anyError = true; results.push(spec + ' -> inválido'); continue; }\n"
            + "    const method = m[1].toUpperCase();\n"
            + "    const url = new URL(m[2], document.baseURI);\n"
            + "    const origin = m[2].startsWith('/') ? null : url.origin;\n"
            + "    const path = url.pathname;\n"
            + "    const anyStatus = m[3] === '*' || String(m[3]).toUpperCase() === 'ANY';\n"
            + "    const expected = anyStatus ? null : (Number(m[3]) || null);\n"
            + "    const name = method + ' ' + (origin || '') + path;\n"
            + "    const hit = entries.find(e => {\n"
            + "      if (e.initiatorType !== 'fetch' && e.initiatorType !== 'xmlhttprequest') return false;\n"
            + "      try {\n"
            + "        const u = new URL(e.name, document.baseURI);\n"
            + "        return u.pathname === path && (!origin || u.origin === origin);\n"
            + "      } catch { return false; }\n"
            + "    });\n"
            + "    if (!hit) { allDone = false; results.push(name + ' -> aguardando após recarga'); continue; }\n"
            + "    const status = hit.responseStatus || 0;\n"
            + "    if (anyStatus) {\n"
            + "      results.push(name + (status > 0 ? ' -> HTTP ' + status : ' -> concluído'));\n"
            + "    } else if (status > 0) {\n"
            + "      const failed = expected ? status !== expected : !(status >= 200 && status < 300);\n"
            + "      if (failed) { anyError = true; results.push(name + ' -> HTTP ' + status + ' (esperado ' + (expected || '2xx') + ')'); }\n"
            + "      else { results.push(name + ' -> HTTP ' + status); }\n"
            + "    } else {\n"
            + "      results.push(name + ' -> concluído');\n"
            + "    }\n"
            + "  }\n"
            + "  const prefix = anyError ? 'ERRO' : (allDone ? 'OK' : 'AGUARDANDO');\n"
            + "  return prefix + ' | ' + results.join(' | ');\n"
            + "})(" + toJsArray(routes) + ");";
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
