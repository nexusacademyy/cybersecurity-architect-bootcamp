#!/usr/bin/env python3
"""apply.py up|down|ps - builds the segmentation bench from network/segments.json.
Every network is a Docker network; every service is a STAND-IN (standin.py).
Development bench, this machine only. 'up' always starts from nothing."""
import json, subprocess, sys
S = json.load(open("network/segments.json"))
IMG, LBL = "python:3.12-alpine", "sa.bench=net"


def d(*a):
    return subprocess.run(["docker", *a], capture_output=True, text=True)


def down():
    for n in S["services"]:
        d("rm", "-f", f"sa-{n}-sidecar", f"sa-{n}")
    for n in S["networks"]:
        d("network", "rm", n)


if sys.argv[1:] == ["down"]:
    down()
    print("bench down")
elif sys.argv[1:] == ["up"]:
    down()
    for n, v in S["networks"].items():
        d("network", "create", "--label", LBL, *(["--internal"] if v["internal"] else []), n)
        print(f"network {n:<22} internal={str(v['internal']).lower()}")
    for n, v in S["services"].items():
        if v.get("kind", "standin") != "standin":
            continue
        nets = v["networks"]
        r = d("run", "-d", "--label", LBL, "--name", f"sa-{n}", "--network", nets[0],
              "-v", f"{subprocess.os.getcwd()}:/repo:ro", IMG, "python3",
              "/repo/network/standin.py", n, v.get("bind", "0.0.0.0"), "8080")
        if r.returncode:
            sys.exit(r.stderr)
        for extra in nets[1:]:
            d("network", "connect", extra, f"sa-{n}")
        print(f"service sa-{n:<10} {v['model']:<18} on {' + '.join(nets)}")
elif sys.argv[1:] == ["ps"]:
    print(d("ps", "--filter", "label=" + LBL, "--format", "{{.Names}}\t{{.Networks}}").stdout, end="")
else:
    sys.exit("usage: apply.py up|down|ps")
