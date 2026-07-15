import os
import sqlite3
from pathlib import Path
from flask import Flask, jsonify

app = Flask(__name__)

DEFAULT_DB_DIR = Path("/tmp") if os.name != "nt" else Path("C:/temp")
DEFAULT_DB_DIR.mkdir(parents=True, exist_ok=True)
DB_PATH = os.getenv("DB_PATH", str(DEFAULT_DB_DIR / "health_api.db"))


def init_db() -> None:
    conn = sqlite3.connect(DB_PATH)
    conn.execute(
        "CREATE TABLE IF NOT EXISTS health_checks (id INTEGER PRIMARY KEY AUTOINCREMENT, created_at TEXT DEFAULT CURRENT_TIMESTAMP)"
    )
    conn.commit()
    conn.close()


init_db()


@app.get("/healthz")
def healthz():
    conn = sqlite3.connect(DB_PATH)
    conn.execute("SELECT 1")
    conn.close()
    return jsonify({"status": "ok", "service": "health-api", "database": "ok"})


@app.get("/")
def index():
    return jsonify({"message": "Hello from Health API", "health": "/healthz"})


if __name__ == "__main__":
    port = int(os.getenv("PORT", "5000"))
    app.run(host="0.0.0.0", port=port)
