# Lists GDScript warnings and errors for every .gd file, through the open Godot editor's language server (port 6005)
# Usage: python3 tools/check_warnings.py .   (from godot-final-project, with the project open in the editor)
import json, socket, sys, time, pathlib, select

root = pathlib.Path(sys.argv[1]).resolve()
sock = socket.create_connection(("127.0.0.1", 6005))
buf = b""
msg_id = 0


def send(method, params, is_request=False):
    global msg_id
    msg = {"jsonrpc": "2.0", "method": method, "params": params}
    if is_request:
        msg_id += 1
        msg["id"] = msg_id
    body = json.dumps(msg).encode()
    sock.sendall(b"Content-Length: %d\r\n\r\n" % len(body) + body)


def read_messages(timeout):
    global buf
    out = []
    end = time.time() + timeout
    while time.time() < end:
        r, _, _ = select.select([sock], [], [], 0.2)
        if r:
            chunk = sock.recv(65536)
            if not chunk:
                break
            buf += chunk
        while b"\r\n\r\n" in buf:
            head, rest = buf.split(b"\r\n\r\n", 1)
            length = int([l for l in head.split(b"\r\n") if l.lower().startswith(b"content-length")][0].split(b":")[1])
            if len(rest) < length:
                break
            out.append(json.loads(rest[:length]))
            buf = rest[length:]
    return out


send("initialize", {"processId": None, "rootUri": root.as_uri(), "capabilities": {}}, True)
read_messages(2)
send("initialized", {})

diagnostics = {}
for path in sorted(root.rglob("*.gd")):
    if "addons" in path.parts or ".godot" in path.parts:
        continue
    send("textDocument/didOpen", {"textDocument": {"uri": path.as_uri(), "languageId": "gdscript", "version": 1, "text": path.read_text()}})
    for m in read_messages(0.6):
        if m.get("method") == "textDocument/publishDiagnostics":
            diagnostics[m["params"]["uri"]] = m["params"]["diagnostics"]
for m in read_messages(2):
    if m.get("method") == "textDocument/publishDiagnostics":
        diagnostics[m["params"]["uri"]] = m["params"]["diagnostics"]

for uri, diags in sorted(diagnostics.items()):
    rel = uri.split(root.as_uri() + "/")[-1]
    for d in diags:
        sev = {1: "ERROR", 2: "WARN", 3: "INFO", 4: "HINT"}.get(d.get("severity"), "?")
        print(f"{rel}:{d['range']['start']['line'] + 1}\t{sev}\t{d.get('code', '')}\t{d['message']}")
print(f"# files with diagnostics: {sum(1 for d in diagnostics.values() if d)} / {len(diagnostics)} reported")
