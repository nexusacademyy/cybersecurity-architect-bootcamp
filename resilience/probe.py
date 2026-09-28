# probe.py - can the backup client delete from the store? Uploads one new unreferenced blob,
# then asks to delete it. 403 = the store refuses deletes; 200 = it allows them.
import hashlib, os, sys, urllib.error, urllib.request
base, body = sys.argv[1], b"kestrel delete probe " + os.urandom(16).hex().encode()
url = f"{base}/data/{hashlib.sha256(body).hexdigest()}"
try:
    urllib.request.urlopen(urllib.request.Request(url, data=body, method="POST"))
    print(urllib.request.urlopen(urllib.request.Request(url, method="DELETE")).status)
except urllib.error.HTTPError as e:
    print(e.code)
