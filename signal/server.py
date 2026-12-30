"""Private 1v1 rendezvous only. Never accepts gameplay or stores a match."""
import argparse
import asyncio
import json
import secrets
import time
import mimetypes
import socket
import threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from shutil import copyfileobj
from urllib.parse import urlsplit
from websockets.asyncio.server import serve
from websockets.exceptions import ConnectionClosed

rooms = {}
ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
GRACE = 15


async def send(ws, **msg):
    if ws:
        try:
            await ws.send(json.dumps(msg))
        except ConnectionClosed:
            pass


async def expire(code, room, seat):
    await asyncio.sleep(GRACE)
    if rooms.get(code) is room and not room["peers"][seat]:
        await close(code, room)


async def close(code, room):
    if rooms.get(code) is not room:
        return
    del rooms[code]
    for peer in room["peers"]:
        if peer:
            await send(peer, op="closed")
            await peer.close()


async def handler(ws):
    room = None
    seat = -1
    try:
        first = json.loads(await asyncio.wait_for(ws.recv(), 10))
        release = first.get("version") if isinstance(first, dict) else None
        if not isinstance(release, str) or not release or len(release) > 32:
            return await send(ws, op="version")
        code = str(first.get("code", ""))
        op = first.get("op")
        if op == "create":
            if len(rooms) >= 500:
                return await send(ws, op="full")
            while True:
                code = "".join(secrets.choice(ALPHABET) for _ in range(6))
                if code not in rooms:
                    break
            room = rooms[code] = dict(version=release, peers=[None, None], keys=[secrets.token_hex(24) for _ in range(2)], joined=False)
            seat = 0
        elif code not in rooms:
            return await send(ws, op="missing")
        elif rooms[code]["version"] != release:
            return await send(ws, op="version")
        elif op == "join":
            room = rooms[code]
            if room["joined"] or not room["peers"][0]:
                return await send(ws, op="full")
            room["joined"] = True
            seat = 1
        elif op == "resume":
            room = rooms[code]
            for idx, token in enumerate(room["keys"]):
                if secrets.compare_digest(str(first.get("key", "")), token):
                    seat = idx
            if seat < 0:
                return await send(ws, op="missing")
        else:
            return
        peers = room["peers"]
        old, peers[seat] = peers[seat], ws
        if old:
            await old.close()
        await send(ws, op="room", code=code, key=room["keys"][seat])
        if all(peers):
            for peer in reversed(peers):
                await send(peer, op="connect")
        started = time.monotonic()
        count = 0
        async for raw in ws:
            if peers[seat] is not ws or rooms.get(code) is not room:
                break
            count += 1
            if time.monotonic() - started > 10:
                count, started = 1, time.monotonic()
            if count > 180:
                break
            packet = json.loads(raw)
            if not isinstance(packet, dict):
                break
            action = packet.get("op")
            if action == "leave":
                return await close(code, room)
            if action in ("ice", "offer", "answer"):
                await send(peers[1-seat], **packet)
    except (ValueError, ConnectionClosed, asyncio.TimeoutError, TypeError):
        pass
    finally:
        if seat >= 0 and room["peers"][seat] is ws and rooms.get(code) is room:
            room["peers"][seat] = None
            await send(room["peers"][1-seat], op="away")
            asyncio.create_task(expire(code, room, seat))


def preview(host, directory):
    # Strict allowlist: never serve the host's current directory or follow symlinks.
    base = Path(directory).resolve(strict=True)
    allowed = {"/" + p.name: p for p in base.glob("index.*")
               if p.suffix in {".pck", ".js", ".html", ".wasm", ".png"} and p.is_file() and not p.is_symlink()}
    if "/index.html" not in allowed:
        raise SystemExit("Please select the exported Web folder.")
    allowed["/"] = allowed["/index.html"]

    class Handler(BaseHTTPRequestHandler):
        def do_GET(self):
            file = allowed.get(urlsplit(self.path).path)
            if not file:
                return self.send_error(404)
            mime = {".wasm": "application/wasm", ".js": "text/javascript"}.get(file.suffix)
            self.send_response(200)
            self.send_header("Content-Type", mime or mimetypes.guess_type(file)[0] or "application/octet-stream")
            self.send_header("Content-Length", str(file.stat().st_size))
            self.end_headers()
            with file.open("rb") as source:
                copyfileobj(source, self.wfile)

    httpd = ThreadingHTTPServer((host, 8765), Handler)
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    print("Open http://127.0.0.1:8765/ on this PC", flush=True)


async def main():
    p = argparse.ArgumentParser()
    p.add_argument("--host", default="127.0.0.1")
    p.add_argument("--port", type=int, default=8787)
    p.add_argument("--web", help="also preview exported index.* files on port 8765")
    args = p.parse_args()
    if args.web:
        preview(args.host, args.web)
    if args.host == "0.0.0.0":
        for ip in socket.gethostbyname_ex(socket.gethostname())[2]:
            if not ip.startswith("127."):
                print(f"LAN room ws://{ip}:{args.port}" + (f"   Web http://{ip}:8765/" if args.web else ""), flush=True)
    async with serve(handler, args.host, args.port, max_size=24576, ping_interval=5, ping_timeout=5, close_timeout=1):
        print(f"Rendezvous ws://{args.host}:{args.port}", flush=True)
        await asyncio.Future()


if __name__ == "__main__":
    try:
        asyncio.run(main())
    except KeyboardInterrupt:
        pass
