"""Serve only the APK download page, logo and published package on the LAN."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parent

class DownloadHandler(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, '.apk': 'application/vnd.android.package-archive'}
    def do_GET(self):
        if urlsplit(self.path).path not in ('/','/index.html','/logo.png','/NavAR-release.apk'):
            self.send_error(404)
            return
        super().do_GET()
    def do_HEAD(self):
        if urlsplit(self.path).path not in ('/','/index.html','/logo.png','/NavAR-release.apk'):
            self.send_error(404)
            return
        super().do_HEAD()
    def end_headers(self):
        self.send_header('Cache-Control','no-store')
        if urlsplit(self.path).path == '/NavAR-release.apk':
            self.send_header('Content-Disposition','attachment; filename="NavAR-release.apk"')
        super().end_headers()
    def list_directory(self,path):
        self.send_error(404)
        return None

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--port',type=int,default=8080)
    args = parser.parse_args()
    server = ThreadingHTTPServer(('0.0.0.0',args.port), partial(DownloadHandler,directory=str(ROOT)))
    print(f'NavAR download server listening on port {args.port}',flush=True)
    server.serve_forever()
