# http_drip_client.py PORT OUT — the other side for tests/stage1/http_deadline.nihil: a client that
# sends a request one byte every 0.2 s (a server must not wait for it forever), then a whole request,
# then one whose answer the server refuses to send; what each got goes to OUT
import socket, sys, threading, time

port, out = int(sys.argv[1]), sys.argv[2]
lines = []

def drip():
    s = socket.create_connection(("127.0.0.1", port))
    try:
        for ch in b"GET /slow HTTP/1.1\r\nHost: localhost\r\nX-Pad: " + b"a" * 100:
            s.send(bytes([ch]))
            time.sleep(0.2)
    except OSError:
        pass
    s.close()

def ask(path):
    s = socket.create_connection(("127.0.0.1", port))
    s.settimeout(20)
    s.sendall(b"GET " + path.encode() + b" HTTP/1.1\r\nHost: localhost\r\n\r\n")
    got = b""
    try:
        while True:
            b = s.recv(4096)
            if not b: break
            got += b
    except OSError:
        pass
    s.close()
    first = got.split(b"\r\n")[0].decode() if got else "(closed, nothing sent)"
    lines.append(path + ": " + first)

t = threading.Thread(target=drip, daemon=True)
t.start()
time.sleep(0.3)
ask("/next")
ask("/bad")
with open(out + ".tmp", "w") as f: f.write("\n".join(lines) + "\n")
import os; os.rename(out + ".tmp", out)
