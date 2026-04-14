import json
import os
from http.server import HTTPServer, BaseHTTPRequestHandler

# Pfad zur Backup-Datei – bitte anpassen!
DATA_FILE = os.path.join(os.path.dirname(__file__), 'freunde_backup.json')

class FreundeHandler(BaseHTTPRequestHandler):
    def log_message(self, format, *args):
        pass

    def _send_response(self, code, data):
        self.send_response(code)
        self.send_header('Content-Type', 'application/json')
        self.send_header('Access-Control-Allow-Origin', '*')
        self.end_headers()
        self.wfile.write(json.dumps(data).encode())

    def do_OPTIONS(self):
        self.send_response(200)
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', 'Content-Type')
        self.end_headers()

    def do_GET(self):
        if self.path == '/freunde':
            if os.path.exists(DATA_FILE):
                with open(DATA_FILE, 'r') as f:
                    data = json.load(f)
                self._send_response(200, data)
            else:
                self._send_response(200, [])
        elif self.path == '/timestamp':
            if os.path.exists(DATA_FILE):
                ts = os.path.getmtime(DATA_FILE)
                self._send_response(200, {'timestamp': ts})
            else:
                self._send_response(200, {'timestamp': 0})
        else:
            self._send_response(404, {'error': 'Not found'})

    def do_POST(self):
        if self.path == '/freunde':
            length = int(self.headers['Content-Length'])
            body = self.rfile.read(length)
            data = json.loads(body)
            with open(DATA_FILE, 'w') as f:
                json.dump(data, f, ensure_ascii=False, indent=2)
            self._send_response(200, {'status': 'ok'})
        else:
            self._send_response(404, {'error': 'Not found'})

if __name__ == '__main__':
    port = int(os.environ.get('PORT', 8766))
    server = HTTPServer(('0.0.0.0', port), FreundeHandler)
    print(f'Freundschafts-Manager Server läuft auf Port {port}...')
    server.serve_forever()
