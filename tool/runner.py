"""Runs Python sent by the razybot app, on this computer only.

    python tool/runner.py

It listens on 127.0.0.1, so other computers cannot reach it. The Android
emulator reaches it as 10.0.2.2. For a phone on a USB cable run
`adb reverse tcp:8765 tcp:8765` and use http://127.0.0.1:8765 in the app.

For a Discord bot, set DISCORD_TOKEN in this terminal before starting.
"""
import json
import os
import secrets
import subprocess
import sys
import tempfile
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = 8765
MAX_OUTPUT = 20_000
KEY = secrets.token_hex(3)


class Run:
    """The one program being run. Starting another stops it."""

    def __init__(self):
        self.lock = threading.Lock()
        self.process = None
        self.output = ''

    def start(self, code):
        self.stop()
        folder = tempfile.mkdtemp(prefix='razybot-')
        path = os.path.join(folder, 'main.py')
        with open(path, 'w', encoding='utf-8') as file:
            file.write(code)
        with self.lock:
            self.output = ''
            self.process = subprocess.Popen(
                [sys.executable, '-u', path], cwd=folder,
                stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT, encoding='utf-8', errors='replace',
                env={**os.environ, 'PYTHONIOENCODING': 'utf-8'})
            process = self.process
        threading.Thread(target=self._read, args=(process,), daemon=True).start()

    def _read(self, process):
        for line in process.stdout:
            with self.lock:
                if process is self.process:
                    self.output = (self.output + line)[-MAX_OUTPUT:]

    def stop(self):
        with self.lock:
            process = self.process
        if process and process.poll() is None:
            process.kill()
            process.wait()

    def state(self):
        with self.lock:
            process, text = self.process, self.output
        token = os.environ.get('DISCORD_TOKEN')
        if token:
            text = text.replace(token, '<DISCORD_TOKEN>')
        code = process.poll() if process else None
        return {'running': bool(process) and code is None, 'exit': code, 'output': text}


run = Run()


class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        self._handle('GET')

    def do_POST(self):
        self._handle('POST')

    def _handle(self, method):
        # Web pages send Origin; the app does not. Both checks must pass.
        if self.headers.get('Origin') or not secrets.compare_digest(
                self.headers.get('X-Runner-Key', '').encode(), KEY.encode()):
            return self._send(403, {'error': 'wrong key'})
        if method == 'GET' and self.path == '/output':
            return self._send(200, run.state())
        if method == 'POST' and self.path == '/stop':
            run.stop()
            return self._send(200, run.state())
        if method == 'POST' and self.path == '/run':
            try:
                size = int(self.headers.get('Content-Length', 0))
                code = json.loads(self.rfile.read(min(size, 200_000)))['code']
                run.start(str(code))
            except (ValueError, KeyError, TypeError, OSError) as error:
                return self._send(400, {'error': str(error)})
            return self._send(200, run.state())
        self._send(404, {'error': 'not found'})

    def _send(self, status, data):
        body = json.dumps(data).encode()
        self.send_response(status)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass


if __name__ == '__main__':
    server = ThreadingHTTPServer(('127.0.0.1', PORT), Handler)
    print(f'razybot runner on port {PORT}')
    print(f'Key to type in the app: {KEY}')
    print('Press Ctrl+C to stop.', flush=True)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
    finally:
        run.stop()
