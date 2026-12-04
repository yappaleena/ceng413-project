import os
from flask import Flask, jsonify

app = Flask(__name__)

APP_ENV = os.getenv("APP_ENV", "development")


@app.get("/health")
def health():
    return jsonify({"status": "ok", "env": APP_ENV}), 200


@app.get("/")
def index():
    return jsonify({
        "app": "CENG413 Requirements, Sprints & Test Tracker",
        "status": "running"
    }), 200


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8080"))
    app.run(host="0.0.0.0", port=port)
