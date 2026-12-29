"""Serve only the local Godot export on the loopback interface."""
from functools import partial
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
import re
import webbrowser

root = Path(__file__).resolve().parent.parent
version = re.search(r'^config/version="([^"]+)"', (root / "game/project.godot").read_text("utf-8"), re.M)[1]
site = root / "builds" / ("v" + version) / "web"
if not (site / "index.html").is_file():
    raise SystemExit(f"Web export missing in {site}")


class Preview(SimpleHTTPRequestHandler):
    extensions_map = {**SimpleHTTPRequestHandler.extensions_map, ".wasm": "application/wasm", ".js": "text/javascript"}

    def end_headers(self):
        self.send_header("Cache-Control", "no-store")
        super().end_headers()


handler = partial(Preview, directory=str(site))
with ThreadingHTTPServer(("127.0.0.1", 8765), handler) as server:
    url = "http://127.0.0.1:8765/"
    print(url, "  Ctrl+C to stop.")
    webbrowser.open(url)
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        pass
