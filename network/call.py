"""call.py URL [--proxy URL] [--ca F] [--cert F --key F] - one GET, from inside a
bench container. Prints the status and the body, or why no answer came back."""
import argparse, socket, ssl, urllib.error, urllib.request
p = argparse.ArgumentParser()
p.add_argument("url"); p.add_argument("--proxy"); p.add_argument("--ca")
p.add_argument("--cert"); p.add_argument("--key")
a = p.parse_args()
ctx = None
if a.url.startswith("https"):
    ctx = ssl.create_default_context(cafile=a.ca)
    ctx.maximum_version = ssl.TLSVersion.TLSv1_2   # refusals arrive in the handshake, the same way every time
    if a.cert:
        ctx.load_cert_chain(a.cert, a.key)
h = [urllib.request.ProxyHandler({"http": a.proxy} if a.proxy else {}), urllib.request.HTTPSHandler(context=ctx)]
try:
    r = urllib.request.build_opener(*h).open(a.url, timeout=3)
    print(r.status, r.read().decode().strip())
except urllib.error.HTTPError as e:
    print(e.code, e.read().decode().strip())
except (urllib.error.URLError, OSError) as e:
    why = getattr(e, "reason", e)
    if isinstance(why, socket.gaierror):
        why = "name does not resolve from here"
    print("no answer:", getattr(why, "reason", None) or why)
