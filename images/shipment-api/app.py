"""Shipment API (Kestrel Freight, fictional) - bench stand-in: answers a shipment's status."""
from flask import Flask, jsonify

app = Flask(__name__)
SHIPMENTS = {"KF-1001": "in transit", "KF-1002": "delivered"}


@app.get("/shipments/<ref>")
def status(ref):
    return jsonify(ref=ref, status=SHIPMENTS.get(ref, "not found"))


@app.get("/health")
def health():
    return jsonify(status="ok")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
