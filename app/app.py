import os
import pymysql
from flask import Flask, jsonify

app = Flask(__name__)

def get_db():
    return pymysql.connect(
        host="127.0.0.1",
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASS"),
        database=os.getenv("DB_NAME"),
        connect_timeout=2
    )

@app.route("/")
def index():
    try:
        conn = get_db()
        conn.close()
        return jsonify({
            "status": "ok",
            "message": "Multi-Tier App Kelompok 6 Running",
            "database": "connected"
        }), 200
    except Exception:
        return jsonify({
            "status": "error",
            "message": "Database temporarily unavailable"
        }), 503

@app.route("/health")
def health():
    return jsonify({"status": "healthy"}), 200

if __name__ == "__main__":
    port = int(os.getenv("APP_PORT", 8000))
    app.run(host="127.0.0.1", port=port)