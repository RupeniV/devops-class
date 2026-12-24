import json, os, urllib.request
from http.server import BaseHTTPRequestHandler, HTTPServer

name = os.getenv("ROLE", "catalog")
build = os.getenv("RELEASE", "local")
peer = os.getenv("PEER", "http://catalog:8000")
hits = errors = 0

class API(BaseHTTPRequestHandler):
    def do_GET(self):
        global hits, errors
        status = 200
        data = dict(app=name, release=build)
        if self.path == "/metrics":
            body = f'lab_requests_total {hits}\nlab_errors_total {errors}\n'
            mime = "text/plain; version=0.0.4"
        else:
            if self.path != "/health":
                hits += 1
                if self.path == "/fail":
                    status = 500
                    data["error"] = "simulated payment failure"
                elif name == "orders":
                    try:
                        with urllib.request.urlopen(peer, timeout=3) as r:
                            data["product"] = json.load(r)["item"]
                    except Exception:
                        status = 503
                        data["error"] = "catalog unavailable"
                else:
                    data["item"] = "sketchbook"
                errors += int(status >= 500)
                print(json.dumps(dict(data, status=status, route=self.path,
                                      severity="ERROR" if status >= 500 else "INFO")),
                      flush=True)
            body = json.dumps(data)
            mime = "application/json"
        self.send_response(status)
        self.send_header("Content-Type", mime)
        self.end_headers()
        self.wfile.write(body.encode())

    def log_message(self, *args):
        pass

if __name__ == "__main__":
    HTTPServer(("0.0.0.0", int(os.getenv("PORT", 8000))), API).serve_forever()
