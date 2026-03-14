from __future__ import annotations

import sqlite3
from pathlib import Path

from functools import wraps

from flask import (
    Flask,
    g,
    redirect,
    render_template,
    request,
    session,
    url_for,
)
from werkzeug.security import check_password_hash, generate_password_hash
from werkzeug.utils import secure_filename


app = Flask(__name__)
app.config["SECRET_KEY"] = "rattle-school-admin-dev"

BASE_DIR = Path(__file__).resolve().parent
DATABASE_PATH = BASE_DIR / "rook_auth.db"
UPLOAD_DIR = BASE_DIR / "static" / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)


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
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS admins (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                username TEXT NOT NULL UNIQUE,
                password_hash TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS courses (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                heading TEXT NOT NULL,
                title TEXT NOT NULL,
                category TEXT NOT NULL,
                level TEXT NOT NULL,
                duration TEXT NOT NULL,
                price INTEGER NOT NULL DEFAULT 0,
                cover_image TEXT NOT NULL,
                description TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS lessons (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                course_id INTEGER NOT NULL,
                name TEXT NOT NULL,
                description TEXT NOT NULL,
                duration TEXT NOT NULL,
                video_url TEXT NOT NULL,
                audio_url TEXT NOT NULL,
                thumbnail_url TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY(course_id) REFERENCES courses(id)
            )
            """
        )
        user_columns = {
            row[1]
            for row in db.execute("PRAGMA table_info(users)").fetchall()
        }
        if "phone" not in user_columns:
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

        course_columns = {
            row[1]
            for row in db.execute("PRAGMA table_info(courses)").fetchall()
        }
        if "heading" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN heading TEXT NOT NULL DEFAULT ''"
            )
        if "cover_image" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN cover_image TEXT NOT NULL DEFAULT ''"
            )

        existing_user = db.execute(
            "SELECT id FROM users WHERE email = ?",
            ("demo@rookacademy.com",),
        ).fetchone()

        existing_admin = db.execute(
            "SELECT id FROM admins WHERE username = ?",
            ("admin",),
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
        if existing_admin is None:
            db.execute(
                """
                INSERT INTO admins (username, password_hash)
                VALUES (?, ?)
                """,
                ("admin", generate_password_hash("1234")),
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


def get_admin_by_username(username: str) -> sqlite3.Row | None:
    return get_db().execute(
        "SELECT id, username, password_hash FROM admins WHERE username = ?",
        (username,),
    ).fetchone()


def admin_required(view):  # type: ignore[no-untyped-def]
    @wraps(view)
    def wrapper(*args, **kwargs):  # type: ignore[no-untyped-def]
        if "admin_id" not in session:
            return redirect(url_for("admin_login"))
        return view(*args, **kwargs)

    return wrapper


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


@app.route("/admin/login", methods=["GET", "POST"])
def admin_login():
    if request.method == "POST":
        username = str(request.form.get("username", "")).strip().lower()
        password = str(request.form.get("password", ""))
        admin = get_admin_by_username(username)
        if admin is None or not check_password_hash(
            admin["password_hash"], password
        ):
            return render_template(
                "admin_login.html",
                error="Invalid username or password.",
                username=username,
            )
        session["admin_id"] = admin["id"]
        session["admin_username"] = admin["username"]
        return redirect(url_for("admin_dashboard"))
    return render_template("admin_login.html", error=None, username="")


@app.get("/admin/logout")
def admin_logout():
    session.clear()
    return redirect(url_for("admin_login"))


@app.get("/admin")
@admin_required
def admin_dashboard():
    db = get_db()
    users_count = db.execute("SELECT COUNT(*) FROM users").fetchone()[0]
    latest_users = db.execute(
        """
        SELECT name, email, phone, created_at
        FROM users
        ORDER BY id DESC
        LIMIT 5
        """
    ).fetchall()
    return render_template(
        "admin_dashboard.html",
        users_count=users_count,
        latest_users=latest_users,
    )


@app.get("/admin/users")
@admin_required
def admin_users():
    users = get_db().execute(
        "SELECT name, email, phone, created_at FROM users ORDER BY id DESC"
    ).fetchall()
    return render_template("admin_users.html", users=users)


@app.route("/admin/courses", methods=["GET", "POST"])
@admin_required
def admin_courses():
    db = get_db()
    if request.method == "POST":
        heading = str(request.form.get("heading", "")).strip()
        title = str(request.form.get("title", "")).strip()
        category = str(request.form.get("category", "")).strip()
        level = str(request.form.get("level", "")).strip()
        duration = str(request.form.get("duration", "")).strip()
        price_value = str(request.form.get("price", "")).strip()
        description = str(request.form.get("description", "")).strip()
        cover_file = request.files.get("cover_image")

        if not heading or not title:
            return render_template(
                "admin_courses.html",
                courses=[],
                error="Heading and title are required.",
            )
        try:
            price = int(price_value or "0")
        except ValueError:
            return render_template(
                "admin_courses.html",
                courses=[],
                error="Price must be a number.",
            )
        cover_path = ""
        if cover_file and cover_file.filename:
            filename = secure_filename(cover_file.filename)
            file_path = UPLOAD_DIR / filename
            cover_file.save(file_path)
            cover_path = f"/static/uploads/{filename}"

        db.execute(
            """
            INSERT INTO courses (
                heading,
                title,
                category,
                level,
                duration,
                price,
                cover_image,
                description
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                heading,
                title,
                category,
                level,
                duration,
                price,
                cover_path,
                description,
            ),
        )
        db.commit()
        return redirect(url_for("admin_courses"))

    courses = db.execute(
        """
        SELECT id, heading, title, category, level, duration, price, created_at
        FROM courses
        ORDER BY id DESC
        """
    ).fetchall()
    return render_template("admin_courses.html", courses=courses, error=None)


@app.get("/admin/courses/<int:course_id>")
@admin_required
def admin_course_detail(course_id: int):
    db = get_db()
    course = db.execute(
        """
        SELECT id, heading, title, category, level, duration, price, cover_image,
               description, created_at
        FROM courses
        WHERE id = ?
        """,
        (course_id,),
    ).fetchone()
    if course is None:
        return redirect(url_for("admin_courses"))
    lessons_count = db.execute(
        "SELECT COUNT(*) FROM lessons WHERE course_id = ?",
        (course_id,),
    ).fetchone()[0]
    return render_template(
        "admin_course_detail.html",
        course=course,
        lessons_count=lessons_count,
    )


@app.route("/admin/courses/<int:course_id>/lessons", methods=["GET", "POST"])
@admin_required
def admin_course_lessons(course_id: int):
    db = get_db()
    course = db.execute(
        "SELECT id, title FROM courses WHERE id = ?",
        (course_id,),
    ).fetchone()
    if course is None:
        return redirect(url_for("admin_courses"))
    if request.method == "POST":
        name = str(request.form.get("name", "")).strip()
        description = str(request.form.get("description", "")).strip()
        duration = str(request.form.get("duration", "")).strip()
        video_url = str(request.form.get("video_url", "")).strip()
        audio_url = str(request.form.get("audio_url", "")).strip()
        thumbnail_url = str(request.form.get("thumbnail_url", "")).strip()

        if not name or not duration:
            lessons = db.execute(
                """
                SELECT name, duration, video_url, audio_url, thumbnail_url
                FROM lessons
                WHERE course_id = ?
                ORDER BY id DESC
                """,
                (course_id,),
            ).fetchall()
            return render_template(
                "admin_lessons.html",
                course=course,
                lessons=lessons,
                error="Lesson name and duration are required.",
            )

        db.execute(
            """
            INSERT INTO lessons (
                course_id, name, description, duration, video_url, audio_url,
                thumbnail_url
            )
            VALUES (?, ?, ?, ?, ?, ?, ?)
            """,
            (
                course_id,
                name,
                description,
                duration,
                video_url,
                audio_url,
                thumbnail_url,
            ),
        )
        db.commit()
        return redirect(url_for("admin_course_lessons", course_id=course_id))

    lessons = db.execute(
        """
        SELECT name, description, duration, video_url, audio_url, thumbnail_url
        FROM lessons
        WHERE course_id = ?
        ORDER BY id DESC
        """,
        (course_id,),
    ).fetchall()
    return render_template(
        "admin_lessons.html",
        course=course,
        lessons=lessons,
        error=None,
    )


@app.get("/api/courses")
def api_courses() -> tuple[dict[str, object], int]:
    courses = get_db().execute(
        """
        SELECT id, heading, title, category, level, duration, price, cover_image,
               description
        FROM courses
        ORDER BY id DESC
        """
    ).fetchall()
    return {
        "courses": [
            {
                "id": row["id"],
                "heading": row["heading"],
                "title": row["title"],
                "category": row["category"],
                "level": row["level"],
                "duration": row["duration"],
                "price": row["price"],
                "cover_image": row["cover_image"],
                "description": row["description"],
            }
            for row in courses
        ]
    }, 200


@app.get("/api/courses/<int:course_id>")
def api_course_detail(course_id: int) -> tuple[dict[str, object], int]:
    course = get_db().execute(
        """
        SELECT id, heading, title, category, level, duration, price, cover_image,
               description
        FROM courses
        WHERE id = ?
        """,
        (course_id,),
    ).fetchone()
    if course is None:
        return {"message": "Course not found."}, 404
    return {
        "course": {
            "id": course["id"],
            "heading": course["heading"],
            "title": course["title"],
            "category": course["category"],
            "level": course["level"],
            "duration": course["duration"],
            "price": course["price"],
            "cover_image": course["cover_image"],
            "description": course["description"],
        }
    }, 200


@app.get("/api/courses/<int:course_id>/lessons")
def api_course_lessons(course_id: int) -> tuple[dict[str, object], int]:
    lessons = get_db().execute(
        """
        SELECT id, name, description, duration, video_url, audio_url,
               thumbnail_url
        FROM lessons
        WHERE course_id = ?
        ORDER BY id ASC
        """,
        (course_id,),
    ).fetchall()
    return {
        "lessons": [
            {
                "id": row["id"],
                "name": row["name"],
                "description": row["description"],
                "duration": row["duration"],
                "video_url": row["video_url"],
                "audio_url": row["audio_url"],
                "thumbnail_url": row["thumbnail_url"],
            }
            for row in lessons
        ]
    }, 200


init_db()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
