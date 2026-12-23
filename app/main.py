"""Minimal service used to exercise the container build."""

from flask import Flask, jsonify

app = Flask(__name__)


@app.get("/health")
def health():
    return jsonify(status="ok")


@app.get("/orders/<int:order_id>")
def order(order_id: int):
    return jsonify(id=order_id, status="shipped")


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000)
