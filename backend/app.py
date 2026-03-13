from __future__ import annotations

import sqlite3
from pathlib import Path

from flask import Flask, g, request
from werkzeug.security import check_password_hash, generate_password_hash


app = Flask(__name__)

BASE_DIR = Path(__file__).resolve().parent
DATABASE_PATH = BASE_DIR / "rook_auth.db"


def get_db() -> sqlite3.Connection:
    if "db" not in g:
        g.db = sqlite3.connect(DATABASE_PATH)
        g.db.row_factory = sqlite3.Row
    return g.db


@app.teardown_appcontext
def close_db(_exception: BaseException | None) -> None:
    db = g.pop("db", None)
    if db is not None:
        db.close()


def init_db() -> None:
    db = sqlite3.connect(DATABASE_PATH)
    try:
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS users (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                name TEXT NOT NULL,
                email TEXT NOT NULL UNIQUE,
                phone TEXT NOT NULL UNIQUE,
                password_hash TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        columns = {
            row[1]
            for row in db.execute("PRAGMA table_info(users)").fetchall()
        }
        if "phone" not in columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN phone TEXT NOT NULL DEFAULT ''"
            )
            db.execute(
                """
                UPDATE users
                SET phone = CASE email
                    WHEN 'demo@rookacademy.com' THEN '9876543210'
                    ELSE 'user_' || id
                END
                WHERE phone = ''
                """
            )
            db.execute(
                "CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone)"
            )
        else:
            db.execute(
                "CREATE UNIQUE INDEX IF NOT EXISTS idx_users_phone ON users(phone)"
            )

        existing_user = db.execute(
            "SELECT id FROM users WHERE email = ?",
            ("demo@rookacademy.com",),
        ).fetchone()

        if existing_user is None:
            db.execute(
                """
                INSERT INTO users (name, email, phone, password_hash)
                VALUES (?, ?, ?, ?)
                """,
                (
                    "Aman Verma",
                    "demo@rookacademy.com",
                    "9876543210",
                    generate_password_hash("rook1234"),
                ),
            )
        db.commit()
    finally:
        db.close()


def user_payload(row: sqlite3.Row) -> dict[str, str]:
    return {
        "name": row["name"],
        "email": row["email"],
        "phone": row["phone"],
    }


def get_user_by_email(email: str) -> sqlite3.Row | None:
    return get_db().execute(
        "SELECT id, name, email, phone, password_hash FROM users WHERE email = ?",
        (email,),
    ).fetchone()


def get_user_by_phone(phone: str) -> sqlite3.Row | None:
    return get_db().execute(
        "SELECT id, name, email, phone, password_hash FROM users WHERE phone = ?",
        (phone,),
    ).fetchone()


@app.get("/health")
def health() -> tuple[dict[str, str], int]:
    return {"status": "ok", "database": str(DATABASE_PATH)}, 200


@app.post("/auth/register")
def register() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    name = str(data.get("name", "")).strip()
    email = str(data.get("email", "")).strip().lower()
    phone = str(data.get("phone", "")).strip()
    password = str(data.get("password", ""))

    if len(name) < 3:
        return {"message": "Enter a valid name."}, 400
    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400
    if email and "@" not in email:
        return {"message": "Enter a valid email."}, 400
    if len(password) < 6:
        return {"message": "Password must be at least 6 characters."}, 400
    if email and get_user_by_email(email) is not None:
        return {"message": "Account already exists for this email."}, 409
    if get_user_by_phone(phone) is not None:
        return {"message": "Account already exists for this phone."}, 409

    safe_email = email or f"{phone}@rook.local"

    db = get_db()
    db.execute(
        """
        INSERT INTO users (name, email, phone, password_hash)
        VALUES (?, ?, ?, ?)
        """,
        (name, safe_email, phone, generate_password_hash(password)),
    )
    db.commit()

    user = get_user_by_phone(phone)
    return {"user": user_payload(user)}, 201


@app.post("/auth/login")
def login() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    email = str(data.get("email", "")).strip().lower()
    phone = str(data.get("phone", "")).strip()
    password = str(data.get("password", ""))

    if not email and not phone:
        return {"message": "Enter email or phone."}, 400

    user = get_user_by_phone(phone) if phone else get_user_by_email(email)
    if user is None or not check_password_hash(user["password_hash"], password):
        return {"message": "Invalid login credentials."}, 401

    return {"user": user_payload(user)}, 200


@app.get("/auth/users")
def list_users() -> tuple[dict[str, object], int]:
    users = get_db().execute(
        "SELECT id, name, email, phone, created_at FROM users ORDER BY id DESC"
    ).fetchall()
    return {
        "users": [
            {
                "name": row["name"],
                "email": row["email"],
                "phone": row["phone"],
                "created_at": row["created_at"],
            }
            for row in users
        ],
        "count": len(users),
    }, 200


init_db()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
