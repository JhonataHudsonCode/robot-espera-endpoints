from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from threading import Thread
from time import sleep
from urllib.parse import urlsplit, parse_qs
from robot.api.deco import keyword

ROBOT_AUTO_KEYWORDS = False
_server = None


class _Handler(BaseHTTPRequestHandler):
    def log_message(self, *args):
        pass

    def do_GET(self):
        url = urlsplit(self.path)
        args = parse_qs(url.query)
        if url.path == '/offline':
            self.close_connection = True
            return
        if url.path == '/':
            content = Path(__file__).with_name('demo.html').read_bytes()
            status = 200
        else:
            delay = {'/api/documentos': 0.5, '/lento': 2}.get(url.path, 0)
            sleep(delay)
            default = 201 if self.command == 'POST' else 200
            status = int(args.get('status', [204 if url.path == '/api/documentos' else default])[0])
            content = b'' if status == 204 else b'Clientes carregados'
        self.send_response(status)
        self.send_header('Content-Type', 'text/html; charset=utf-8' if url.path == '/' else 'text/plain')
        self.send_header('Cache-Control', 'no-store')
        self.end_headers()
        try:
            self.wfile.write(content)
        except OSError:
            pass

    do_POST = do_GET


@keyword('Iniciar Servidor Local')
def iniciar():
    global _server
    _server = ThreadingHTTPServer(('127.0.0.1', 0), _Handler)
    Thread(target=_server.serve_forever, daemon=True).start()
    return f'http://127.0.0.1:{_server.server_port}'


@keyword('Parar Servidor Local')
def parar():
    if _server:
        _server.shutdown()
        _server.server_close()
