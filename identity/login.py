#!/usr/bin/env python3
"""login.py USER [--no-challenge] [--no-verifier] [--step-up] - plays the user's browser
through the authorization code flow with PKCE against the bench realm, as the public client
customer-portal. --step-up signs in, then asks the SAME session for acr gold.
Bench only: the password and one-time-code secret come from .bench/users.json."""
import base64, hashlib, hmac, html, json, os, re, struct, sys, time
import urllib.error, urllib.parse, urllib.request
from pathlib import Path

BASE = "http://127.0.0.1:8180/realms/kestrel/protocol/openid-connect"
CLIENT, REDIRECT = "customer-portal", "http://127.0.0.1:8900/callback"
BENCH = Path(__file__).resolve().parent / ".bench"
user, opts = sys.argv[1], sys.argv[2:]
secret = json.loads((BENCH / "users.json").read_text())[user]
b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b"=").decode()
jar = {}  # the browser's cookies (the bench is plain http)


class Stay(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *a, **k):
        return None


web = urllib.request.build_opener(Stay)


def call(url, form=None):
    data = urllib.parse.urlencode(form).encode() if form is not None else None
    req = urllib.request.Request(url, data, {"Cookie": "; ".join(f"{k}={v}" for k, v in jar.items())})
    try:
        r = web.open(req)
    except urllib.error.HTTPError as e:
        r = e
    for c in r.headers.get_all("Set-Cookie") or []:
        k, v = c.split(";")[0].split("=", 1)
        jar[k] = v
    return r.status, r.headers, r.read().decode()


def code_now():  # what the user's authenticator app shows right now
    h = hmac.new(secret["otp"].encode(), struct.pack(">Q", int(time.time()) // 30), hashlib.sha1).digest()
    o = h[-1] & 15
    return "%06d" % ((struct.unpack(">I", h[o:o + 4])[0] & 0x7FFFFFFF) % 1000000)


def sign_in(acr=None):
    verifier = b64(os.urandom(32))
    q = {"client_id": CLIENT, "redirect_uri": REDIRECT, "response_type": "code", "scope": "openid",
         "state": b64(os.urandom(8))}
    if "--no-challenge" not in opts:
        challenge = b64(hashlib.sha256(verifier.encode()).digest())  # RFC 7636: S256
        q |= {"code_challenge": challenge, "code_challenge_method": "S256"}
        print(f"client    verifier {len(verifier)} chars kept, S256 challenge sent")
    else:
        print("client    no challenge sent")
    if acr:
        q["acr_values"] = acr
        print(f"client    asks for acr {acr}")
    st, h, body = call(BASE + "/auth?" + urllib.parse.urlencode(q))
    used = None
    while st != 302:
        form = re.search(r'<form[^>]*id="kc-(form-login|otp-login-form)"[^>]*action="([^"]+)"', body)
        if not form:
            err = re.search(r'class="[^"]*(?:instruction|error)[^"]*"[^>]*>\s*([^<]+)', body)
            sys.exit(f"idp       HTTP {st}: {html.unescape(err.group(1)).strip() if err else 'no form'}")
        if form.group(1) == "form-login":
            print(f"idp       password page -> {user} signs in")
            st, h, body = call(html.unescape(form.group(2)), {"username": user, "password": secret["password"]})
        else:
            if used == code_now():  # a code is accepted once: wait for the next one, like a person
                print("idp       code already used - waiting for the next one")
                time.sleep(31 - time.time() % 30)
            used = code_now()
            print("idp       one-time code page -> code from the authenticator")
            st, h, body = call(html.unescape(form.group(2)), {"otp": used})
    back = urllib.parse.parse_qs(urllib.parse.urlparse(h["Location"]).query)
    if "error" in back:
        sys.exit(f"redirect  error={back['error'][0]}: {back.get('error_description', [''])[0]}")
    print(f"redirect  code received, state matches: {back['state'][0] == q['state']}")
    tok = {"grant_type": "authorization_code", "code": back["code"][0],
           "client_id": CLIENT, "redirect_uri": REDIRECT}
    if "--no-verifier" not in opts:
        tok["code_verifier"] = verifier
    st, h, body = call(BASE + "/token", tok)
    ans = json.loads(body)
    if st != 200:
        sys.exit(f"token     HTTP {st} {ans.get('error')}: {ans.get('error_description')}")
    claims = json.loads(base64.urlsafe_b64decode(ans["access_token"].split(".")[1] + "=="))
    (BENCH / "last-token.jwt").write_text(ans["access_token"])
    (BENCH / "last-id-token.jwt").write_text(ans["id_token"])  # S14: the ID token is kept too
    (BENCH / "last-token.json").write_text(json.dumps(claims, indent=1))
    print(f"token     HTTP 200, lifetime {ans['expires_in']} s, acr {claims.get('acr')} -> .bench/last-token.json")


sign_in()
if "--step-up" in opts:
    sign_in("gold")
