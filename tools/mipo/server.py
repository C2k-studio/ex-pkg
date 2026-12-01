# a small server for the tests of mipo: PORT is printed; every kind of answer that the checks look at
import http.server, json, sys
class H(http.server.BaseHTTPRequestHandler):
    protocol_version = 'HTTP/1.1'
    def log_message(self, *a): pass
    def send(self, code, body=b'', headers=(), ctype='text/html'):
        self.send_response_only(code)
        self.send_header('Content-Type', ctype); self.send_header('Content-Length', str(len(body))); self.send_header('Connection', 'close')
        for k, v in headers: self.send_header(k, v)
        self.end_headers()
        if self.command != 'HEAD': self.wfile.write(body)
    def do_HEAD(self): self.do_GET()
    def do_GET(self):
        p = self.path
        if p == '/':
            page = b'<html><head><title>Mipo Test</title></head><body><a href="/ok">ok</a> <a href="/missing">gone</a> <a href="/redir#top">r</a> <a href="https://other.example/x">out</a> <a href="mailto:a@b.c">m</a><form action="/echo"></form><script src="/app.js"></script></body></html>'
            self.send(200, page, [('Server', 'TestSrv/1.2.3'), ('X-Powered-By', 'Py'), ('Set-Cookie', 'sid=1'), ('Access-Control-Allow-Origin', '*'), ('Access-Control-Allow-Credentials', 'true')])
        elif p == '/good':
            self.send(200, b'<html><title>Good</title></html>', [('Server', 'srv'), ('Content-Security-Policy', "default-src 'self'"), ('X-Content-Type-Options', 'nosniff'), ('X-Frame-Options', 'DENY'), ('Referrer-Policy', 'no-referrer'), ('Permissions-Policy', 'camera=()'), ('Set-Cookie', 'sid=1; HttpOnly; SameSite=Lax')])
        elif p == '/ok': self.send(200, b'ok body', ctype='text/plain')
        elif p == '/app.js': self.send(200, b'1', ctype='text/javascript')
        elif p == '/redir': self.send(302, b'', [('Location', '/ok')])
        elif p == '/robots.txt': self.send(200, b'User-agent: *', ctype='text/plain')
        elif p == '/hang': self.send(204)
        else: self.send(404, b'no')
    def do_POST(self):
        n = int(self.headers.get('Content-Length', '0')); body = self.rfile.read(n).decode()
        out = json.dumps({'method': 'POST', 'body': body, 'type': self.headers.get('Content-Type', ''), 'x': self.headers.get('X-T', '')}).encode()
        self.send(200, out, ctype='application/json')
s = http.server.ThreadingHTTPServer(('127.0.0.1', 0), H)
print(s.server_address[1], flush=True)
s.serve_forever()
