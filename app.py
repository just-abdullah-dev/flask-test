"""Minimal Flask app — always starts; DB is best-effort."""

import os

from flask import Flask, jsonify

from database import check_database

app = Flask(__name__)


def _payload():
    db = check_database()
    return {
        "server": "running",
        "stack": "flask",
        "message": "Server is running",
        "env_configured": db["env_configured"],
        "database_connected": db["connected"],
        "database": db,
    }


@app.get("/")
def root():
    return jsonify(_payload())


@app.get("/health")
def health():
    """Lightweight health check for deploy platforms / load balancers."""
    body = _payload()
    body["status"] = "ok"
    return jsonify(body)


@app.get("/db")
def db_status():
    """Explicit database probe endpoint."""
    return jsonify(check_database())


if __name__ == "__main__":
    port = int(os.getenv("PORT", "8002"))
    app.run(host="0.0.0.0", port=port)
