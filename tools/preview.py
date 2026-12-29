"""Serve only the two lighting lab downloads through the private Cloud preview."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import copyfileobj

class Download(BaseHTTPRequestHandler):
    def do_HEAD(self):
        self.do_GET(head=True)

    def do_GET(self, head=False):
        path = self.path.split('?')[0]
        if path not in ('/LightingLab.apk', '/LightingLab.zip'):
            self.send_error(404)
            return
        file = Path(__file__).resolve().parent.parent / 'build' / path[1:]
        if not file.is_file() or file.is_symlink():
            self.send_error(404)
            return
        self.send_response(200)
        self.send_header('Content-Type', 'application/zip' if file.suffix == '.zip' else 'application/vnd.android.package-archive')
        self.send_header('Content-Length', str(file.stat().st_size))
        self.send_header('Content-Disposition', f'attachment; filename="{file.name}"')
        self.send_header('Cache-Control', 'private, no-store')
        self.end_headers()
        if not head:
            with file.open('rb') as src:
                copyfileobj(src, self.wfile)

if __name__ == '__main__':
    ThreadingHTTPServer(('0.0.0.0', 3000), Download).serve_forever()
