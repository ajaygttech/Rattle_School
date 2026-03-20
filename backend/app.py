from __future__ import annotations

import os
import sqlite3
import hmac
import hashlib
import mimetypes
from datetime import datetime, timedelta, timezone
from pathlib import Path
from uuid import uuid4
from itertools import zip_longest
from random import randint
from zipfile import ZipFile
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

from functools import wraps
from dotenv import load_dotenv

from flask import (
    Flask,
    Response,
    abort,
    g,
    redirect,
    render_template,
    request,
    send_file,
    session,
    url_for,
)
from werkzeug.security import check_password_hash, generate_password_hash
from werkzeug.utils import secure_filename

load_dotenv()

app = Flask(__name__)
app.config["SECRET_KEY"] = "rattle-school-admin-dev"

OTP_EXPIRY_SECONDS = int(os.getenv("OTP_EXPIRY_SECONDS", "300"))
OTP_LENGTH = int(os.getenv("OTP_LENGTH", "4"))
TWOFACTOR_API_KEY = os.getenv("TWOFACTOR_API_KEY", "").strip()
TWOFACTOR_DLT_HEADER = os.getenv("TWOFACTOR_DLT_HEADER", "").strip()
TWOFACTOR_DLT_PEID = os.getenv("TWOFACTOR_DLT_PEID", "").strip()
TWOFACTOR_DLT_CTID = os.getenv("TWOFACTOR_DLT_CTID", "").strip()
MEDIA_SIGNING_SECRET = os.getenv(
    "MEDIA_SIGNING_SECRET",
    "rattle-media-signing-dev",
).strip()
MEDIA_URL_TTL_SECONDS = int(os.getenv("MEDIA_URL_TTL_SECONDS", "900"))
DEV_OTP_FALLBACK = os.getenv("DEV_OTP_FALLBACK", "1").strip().lower() not in {
    "0",
    "false",
    "no",
}
TWOFACTOR_OTP_TEMPLATE = os.getenv(
    "TWOFACTOR_OTP_TEMPLATE",
    "{otp} is your Rattle verification code. Do not share it.",
).strip()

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


@app.before_request
def log_request() -> None:
    print(f"[REQ] {request.method} {request.path}")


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
                creator_name TEXT NOT NULL DEFAULT '',
                is_featured INTEGER NOT NULL DEFAULT 0,
                category TEXT NOT NULL,
                level TEXT NOT NULL,
                course_type TEXT NOT NULL DEFAULT 'video',
                duration TEXT NOT NULL,
                price INTEGER NOT NULL DEFAULT 0,
                cover_image TEXT NOT NULL,
                description TEXT NOT NULL,
                details TEXT NOT NULL DEFAULT '',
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
                media_type TEXT NOT NULL DEFAULT 'video',
                media_url TEXT NOT NULL DEFAULT '',
                video_url TEXT NOT NULL,
                audio_url TEXT NOT NULL,
                thumbnail_url TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                FOREIGN KEY(course_id) REFERENCES courses(id)
            )
            """
        )
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS otp_requests (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                phone TEXT NOT NULL,
                purpose TEXT NOT NULL,
                otp_hash TEXT NOT NULL,
                expires_at TEXT NOT NULL,
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        db.execute(
            """
            CREATE TABLE IF NOT EXISTS announcements (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                title TEXT NOT NULL,
                message TEXT NOT NULL,
                image_url TEXT NOT NULL DEFAULT '',
                link_url TEXT NOT NULL DEFAULT '',
                created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
            )
            """
        )
        announcement_columns = {
            row[1]
            for row in db.execute("PRAGMA table_info(announcements)").fetchall()
        }
        if "link_url" not in announcement_columns:
            db.execute(
                "ALTER TABLE announcements ADD COLUMN link_url TEXT NOT NULL DEFAULT ''"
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
        if "address" not in user_columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN address TEXT NOT NULL DEFAULT ''"
            )
        if "learner_level" not in user_columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN learner_level TEXT NOT NULL DEFAULT ''"
            )
        if "current_track" not in user_columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN current_track TEXT NOT NULL DEFAULT ''"
            )
        if "weekly_commitment" not in user_columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN weekly_commitment TEXT NOT NULL DEFAULT ''"
            )
        if "certificates_earned" not in user_columns:
            db.execute(
                "ALTER TABLE users ADD COLUMN certificates_earned INTEGER NOT NULL DEFAULT 0"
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
        if "creator_name" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN creator_name TEXT NOT NULL DEFAULT ''"
            )
        if "is_featured" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN is_featured INTEGER NOT NULL DEFAULT 0"
            )
        if "course_type" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN course_type TEXT NOT NULL DEFAULT 'video'"
            )
        if "details" not in course_columns:
            db.execute(
                "ALTER TABLE courses ADD COLUMN details TEXT NOT NULL DEFAULT ''"
            )

        lesson_columns = {
            row[1]
            for row in db.execute("PRAGMA table_info(lessons)").fetchall()
        }
        if "media_type" not in lesson_columns:
            db.execute(
                "ALTER TABLE lessons ADD COLUMN media_type TEXT NOT NULL DEFAULT 'video'"
            )
        if "media_url" not in lesson_columns:
            db.execute(
                "ALTER TABLE lessons ADD COLUMN media_url TEXT NOT NULL DEFAULT ''"
            )
            db.execute(
                """
                UPDATE lessons
                SET media_url = CASE
                    WHEN video_url != '' THEN video_url
                    WHEN audio_url != '' THEN audio_url
                    ELSE ''
                END
                """
            )
        if "stream_kind" not in lesson_columns:
            db.execute(
                "ALTER TABLE lessons ADD COLUMN stream_kind TEXT NOT NULL DEFAULT 'file'"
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


def user_payload(row: sqlite3.Row) -> dict[str, object]:
    return {
        "name": row["name"],
        "email": display_email(row["email"]),
        "phone": row["phone"],
        "address": row["address"] if "address" in row.keys() else "",
        "learner_level": row["learner_level"]
        if "learner_level" in row.keys()
        else "",
        "current_track": row["current_track"] if "current_track" in row.keys() else "",
        "weekly_commitment": row["weekly_commitment"]
        if "weekly_commitment" in row.keys()
        else "",
        "certificates_earned": row["certificates_earned"]
        if "certificates_earned" in row.keys()
        else 0,
    }


def is_placeholder_email(email: str) -> bool:
    normalized = email.strip().lower()
    return normalized.endswith("@rook.local") or normalized.endswith(
        "@placeholder.invalid"
    )


def display_email(email: str) -> str:
    return "" if is_placeholder_email(email) else email


def internal_placeholder_email(phone: str) -> str:
    return f"{normalize_phone(phone)}@placeholder.invalid"


def announcement_payload(row: sqlite3.Row) -> dict[str, object]:
    return {
        "id": row["id"],
        "title": row["title"],
        "message": row["message"],
        "image_url": row["image_url"],
        "link_url": row["link_url"] if "link_url" in row.keys() else "",
        "created_at": row["created_at"],
    }


def save_uploaded_file(file_storage, subdir: str) -> str:  # type: ignore[no-untyped-def]
    if file_storage is None or not file_storage.filename:
        return ""
    target_dir = UPLOAD_DIR / subdir
    target_dir.mkdir(parents=True, exist_ok=True)
    safe_name = secure_filename(file_storage.filename)
    if not safe_name:
        return ""
    filename = f"{uuid4().hex}_{safe_name}"
    file_path = target_dir / filename
    file_storage.save(file_path)
    return f"/static/uploads/{subdir}/{filename}"


def lesson_media_url(row: sqlite3.Row) -> str:
    media_url = row["media_url"] if "media_url" in row.keys() else ""
    if media_url:
        return media_url
    media_type = row["media_type"] if "media_type" in row.keys() else "video"
    if media_type == "audio":
        return row["audio_url"]
    return row["video_url"]


def lesson_stream_kind(row: sqlite3.Row) -> str:
    stream_kind = row["stream_kind"] if "stream_kind" in row.keys() else "file"
    return stream_kind or "file"


def sign_media_path(path: str, expires: int) -> str:
    payload = f"{path}|{expires}".encode("utf-8")
    return hmac.new(
        MEDIA_SIGNING_SECRET.encode("utf-8"),
        payload,
        hashlib.sha256,
    ).hexdigest()


def build_signed_media_url(lesson_id: int, asset_path: str) -> str:
    expires = int(datetime.now(timezone.utc).timestamp()) + MEDIA_URL_TTL_SECONDS
    signature = sign_media_path(asset_path, expires)
    return (
        f"/api/lessons/{lesson_id}/media"
        f"?path={asset_path}&expires={expires}&signature={signature}"
    )


def validate_signed_media_path(path: str, expires_raw: str, signature: str) -> bool:
    try:
        expires = int(expires_raw)
    except ValueError:
        return False

    now = int(datetime.now(timezone.utc).timestamp())
    if expires < now:
        return False

    expected = sign_media_path(path, expires)
    return hmac.compare_digest(expected, signature)


def resolve_local_media_path(asset_path: str) -> Path | None:
    normalized = asset_path.strip()
    if not normalized.startswith("/static/uploads/"):
        return None
    relative = normalized.removeprefix("/static/uploads/")
    candidate = (UPLOAD_DIR / relative).resolve()
    try:
        candidate.relative_to(UPLOAD_DIR.resolve())
    except ValueError:
        return None
    return candidate


def extract_hls_package(file_storage, subdir: str) -> tuple[str, str]:  # type: ignore[no-untyped-def]
    target_dir = UPLOAD_DIR / subdir / uuid4().hex
    target_dir.mkdir(parents=True, exist_ok=True)
    safe_name = secure_filename(file_storage.filename or "")
    archive_path = target_dir / (safe_name or "stream.zip")
    file_storage.save(archive_path)

    with ZipFile(archive_path, "r") as archive:
        archive.extractall(target_dir)
    archive_path.unlink(missing_ok=True)

    manifests = sorted(target_dir.rglob("*.m3u8"))
    if not manifests:
        raise RuntimeError("HLS package must contain at least one .m3u8 file.")

    preferred = next(
        (item for item in manifests if item.name.lower() in {"master.m3u8", "index.m3u8"}),
        manifests[0],
    )
    manifest_relative = preferred.relative_to(UPLOAD_DIR).as_posix()
    return f"/static/uploads/{manifest_relative}", "hls"


def store_lesson_media(file_storage, media_type: str) -> tuple[str, str]:  # type: ignore[no-untyped-def]
    if file_storage is None or not file_storage.filename:
        return "", "file"

    safe_name = secure_filename(file_storage.filename)
    if media_type == "video" and safe_name.lower().endswith(".zip"):
        return extract_hls_package(file_storage, "lessons")
    return save_uploaded_file(file_storage, "lessons"), "file"


def rewrite_hls_manifest(
    manifest_path: Path,
    lesson_id: int,
) -> str:
    lines = manifest_path.read_text(encoding="utf-8").splitlines()
    rewritten: list[str] = []
    manifest_dir = manifest_path.parent

    for line in lines:
        stripped = line.strip()
        if not stripped or stripped.startswith("#"):
            rewritten.append(line)
            continue
        if stripped.startswith("http://") or stripped.startswith("https://"):
            rewritten.append(line)
            continue

        target_path = (manifest_dir / stripped).resolve()
        try:
            target_path.relative_to(UPLOAD_DIR.resolve())
        except ValueError:
            rewritten.append(line)
            continue

        target_asset_path = f"/static/uploads/{target_path.relative_to(UPLOAD_DIR).as_posix()}"
        rewritten.append(build_signed_media_url(lesson_id, target_asset_path))

    return "\n".join(rewritten) + "\n"


def get_user_by_email(email: str) -> sqlite3.Row | None:
    return get_db().execute(
        "SELECT id, name, email, phone, password_hash FROM users WHERE email = ?",
        (email,),
    ).fetchone()


def get_user_by_phone(phone: str) -> sqlite3.Row | None:
    return get_db().execute(
        """
        SELECT id, name, email, phone, password_hash, address, learner_level,
               current_track, weekly_commitment, certificates_earned
        FROM users
        WHERE phone = ?
        """,
        (phone,),
    ).fetchone()


def normalize_phone(phone: str) -> str:
    digits = ''.join(char for char in phone if char.isdigit())
    if len(digits) > 10:
        digits = digits[-10:]
    return digits


def create_otp(phone: str, purpose: str) -> str:
    otp = ''.join(str(randint(0, 9)) for _ in range(max(OTP_LENGTH, 4)))
    expires_at = datetime.now(timezone.utc) + timedelta(seconds=OTP_EXPIRY_SECONDS)
    db = get_db()
    db.execute(
        "DELETE FROM otp_requests WHERE phone = ? AND purpose = ?",
        (phone, purpose),
    )
    db.execute(
        """
        INSERT INTO otp_requests (phone, purpose, otp_hash, expires_at)
        VALUES (?, ?, ?, ?)
        """,
        (
            phone,
            purpose,
            generate_password_hash(otp),
            expires_at.isoformat(),
        ),
    )
    db.commit()
    return otp


def verify_otp(phone: str, purpose: str, otp: str) -> bool:
    row = get_db().execute(
        """
        SELECT id, otp_hash, expires_at
        FROM otp_requests
        WHERE phone = ? AND purpose = ?
        ORDER BY id DESC
        LIMIT 1
        """,
        (phone, purpose),
    ).fetchone()
    if row is None:
        return False
    expires_at = datetime.fromisoformat(row["expires_at"])
    if expires_at < datetime.now(timezone.utc):
        return False
    if not check_password_hash(row["otp_hash"], otp):
        return False
    get_db().execute("DELETE FROM otp_requests WHERE id = ?", (row["id"],))
    get_db().commit()
    return True


def send_real_otp(phone: str, otp: str) -> str | None:
    if not TWOFACTOR_API_KEY:
        if DEV_OTP_FALLBACK:
            print(f"[DEV OTP] phone={phone} otp={otp}")
            return otp
        raise RuntimeError("TWOFACTOR_API_KEY is not configured.")
    if TWOFACTOR_DLT_CTID:
        if not TWOFACTOR_DLT_HEADER:
            raise RuntimeError("TWOFACTOR_DLT_HEADER is not configured.")
        if not TWOFACTOR_DLT_PEID:
            raise RuntimeError("TWOFACTOR_DLT_PEID is not configured.")

        message = TWOFACTOR_OTP_TEMPLATE.format(otp=otp)
        query = urlencode(
            {
                "module": "TRANS_SMS",
                "apikey": TWOFACTOR_API_KEY,
                "to": phone,
                "from": TWOFACTOR_DLT_HEADER,
                "msg": message,
                "peid": TWOFACTOR_DLT_PEID,
                "ctid": TWOFACTOR_DLT_CTID,
            }
        )
        url = f"https://2factor.in/API/R1/?{query}"
        request = Request(url=url, method="GET")
        try:
            with urlopen(request, timeout=15) as response:
                body = response.read().decode("utf-8", errors="replace")
                print(
                    f"[2Factor] Transactional SMS OTP response for {phone}: status={response.status} body={body}"
                )
                if response.status < 200 or response.status >= 300:
                    raise RuntimeError("OTP provider returned a non-success response.")
            return None
        except (HTTPError, URLError) as error:
            print(f"[2Factor] Transactional SMS OTP error for {phone}: {error}")
            raise RuntimeError(f"Failed to send OTP: {error}") from error

    print(
        f"[2Factor] CTID not configured for {phone}. Falling back to SMS OTP API."
    )
    url = f"https://2factor.in/API/V1/{TWOFACTOR_API_KEY}/SMS/{phone}/{otp}"
    request = Request(url=url, method="POST")
    try:
        with urlopen(request, timeout=15) as response:
            body = response.read().decode("utf-8", errors="replace")
            print(
                f"[2Factor] SMS OTP response for {phone}: status={response.status} body={body}"
            )
            if response.status < 200 or response.status >= 300:
                raise RuntimeError("OTP provider returned a non-success response.")
        return None
    except (HTTPError, URLError) as error:
        print(f"[2Factor] SMS OTP error for {phone}: {error}")
        raise RuntimeError(f"Failed to send OTP: {error}") from error


@app.get("/auth/profile/<phone>")
def get_profile(phone: str) -> tuple[dict[str, object], int]:
    user = get_user_by_phone(phone.strip())
    if user is None:
        return {"message": "Profile not found."}, 404
    return {"user": user_payload(user)}, 200


@app.put("/auth/profile/<phone>")
def update_profile(phone: str) -> tuple[dict[str, object], int]:
    existing_user = get_user_by_phone(phone.strip())
    if existing_user is None:
        return {"message": "Profile not found."}, 404

    data = request.get_json(silent=True) or {}
    name = str(data.get("name", existing_user["name"])).strip()
    email = str(data.get("email", existing_user["email"])).strip().lower()
    address = str(data.get("address", existing_user["address"])).strip()
    learner_level = str(
        data.get("learner_level", existing_user["learner_level"])
    ).strip()
    current_track = str(
        data.get("current_track", existing_user["current_track"])
    ).strip()
    weekly_commitment = str(
        data.get("weekly_commitment", existing_user["weekly_commitment"])
    ).strip()
    certificates_earned_raw = data.get(
        "certificates_earned", existing_user["certificates_earned"]
    )

    if len(name) < 3:
        return {"message": "Enter a valid name."}, 400
    if email and "@" not in email:
        return {"message": "Enter a valid email."}, 400

    try:
        certificates_earned = max(int(certificates_earned_raw), 0)
    except (TypeError, ValueError):
        return {"message": "Certificates earned must be a number."}, 400

    db = get_db()
    db.execute(
        """
        UPDATE users
        SET name = ?, email = ?, address = ?, learner_level = ?,
            current_track = ?, weekly_commitment = ?, certificates_earned = ?
        WHERE phone = ?
        """,
        (
            name,
            email or existing_user["email"],
            address,
            learner_level,
            current_track,
            weekly_commitment,
            certificates_earned,
            phone.strip(),
        ),
    )
    db.commit()

    user = get_user_by_phone(phone.strip())
    return {"user": user_payload(user)}, 200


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

    safe_email = email or internal_placeholder_email(phone)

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


@app.post("/auth/mobile/login")
def mobile_login() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    phone = normalize_phone(str(data.get("phone", "")))

    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400

    user = get_user_by_phone(phone)
    if user is None:
        return {
            "message": "This mobile number is not registered. Please register with OTP.",
            "requires_registration": True,
        }, 404

    return {
        "user": user_payload(user),
        "requires_registration": False,
    }, 200


@app.post("/auth/mobile/send-login-otp")
def send_mobile_login_otp() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    phone = normalize_phone(str(data.get("phone", "")))

    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400

    user = get_user_by_phone(phone)
    if user is None:
        return {
            "message": "This mobile number is not registered. Please register with OTP.",
            "requires_registration": True,
        }, 404

    try:
        otp = create_otp(phone, "login")
        debug_otp = send_real_otp(phone, otp)
    except RuntimeError as error:
        return {"message": str(error)}, 500

    response = {
        "message": "Login OTP sent successfully.",
        "otp_sent": True,
    }
    if debug_otp is not None:
        response["message"] = (
            "Login OTP generated in dev mode. Use the code shown in backend logs."
        )
        response["debug_otp"] = debug_otp
    return response, 200


@app.post("/auth/mobile/verify-login-otp")
def verify_mobile_login_otp() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    phone = normalize_phone(str(data.get("phone", "")))
    otp = str(data.get("otp", "")).strip()

    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400
    if not verify_otp(phone, "login", otp):
        return {"message": "Invalid OTP."}, 401

    user = get_user_by_phone(phone)
    if user is None:
        return {
            "message": "This mobile number is not registered. Please register with OTP.",
            "requires_registration": True,
        }, 404

    return {"user": user_payload(user)}, 200


@app.post("/auth/mobile/send-otp")
def send_mobile_otp() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    name = str(data.get("name", "")).strip()
    phone = normalize_phone(str(data.get("phone", "")))

    if len(name) < 3:
        return {"message": "Enter a valid name."}, 400
    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400
    if get_user_by_phone(phone) is not None:
        return {"message": "Account already exists for this phone."}, 409

    try:
        otp = create_otp(phone, "register")
        debug_otp = send_real_otp(phone, otp)
    except RuntimeError as error:
        return {"message": str(error)}, 500

    response = {
        "message": "OTP sent successfully.",
        "otp_sent": True,
    }
    if debug_otp is not None:
        response["message"] = (
            "Registration OTP generated in dev mode. Use the code shown in backend logs."
        )
        response["debug_otp"] = debug_otp
    return response, 200


@app.post("/auth/mobile/verify-otp")
def verify_mobile_otp() -> tuple[dict[str, object], int]:
    data = request.get_json(silent=True) or {}
    name = str(data.get("name", "")).strip()
    phone = normalize_phone(str(data.get("phone", "")))
    otp = str(data.get("otp", "")).strip()

    if len(name) < 3:
        return {"message": "Enter a valid name."}, 400
    if len(phone) < 10 or not phone.isdigit():
        return {"message": "Enter a valid phone number."}, 400
    if not verify_otp(phone, "register", otp):
        return {"message": "Invalid OTP."}, 401
    if get_user_by_phone(phone) is not None:
        return {"message": "Account already exists for this phone."}, 409

    safe_email = internal_placeholder_email(phone)
    db = get_db()
    db.execute(
        """
        INSERT INTO users (name, email, phone, password_hash)
        VALUES (?, ?, ?, ?)
        """,
        (
            name,
            safe_email,
            phone,
            generate_password_hash(uuid4().hex),
        ),
    )
    db.commit()

    user = get_user_by_phone(phone)
    return {"user": user_payload(user)}, 201


@app.get("/auth/users")
def list_users() -> tuple[dict[str, object], int]:
    users = get_db().execute(
        "SELECT id, name, email, phone, created_at FROM users ORDER BY id DESC"
    ).fetchall()
    return {
        "users": [
            {
                "name": row["name"],
                "email": display_email(row["email"]),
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
    rows = get_db().execute(
        "SELECT name, email, phone, created_at FROM users ORDER BY id DESC"
    ).fetchall()
    users = [
        {
            "name": row["name"],
            "email": display_email(row["email"]),
            "phone": row["phone"],
            "created_at": row["created_at"],
        }
        for row in rows
    ]
    return render_template("admin_users.html", users=users)


@app.route("/admin/announcements", methods=["GET", "POST"])
@admin_required
def admin_announcements():
    db = get_db()

    def load_announcements():
        return db.execute(
            """
            SELECT id, title, message, image_url, link_url, created_at
            FROM announcements
            ORDER BY id DESC
            """
        ).fetchall()

    if request.method == "POST":
        title = str(request.form.get("title", "")).strip()
        message = str(request.form.get("message", "")).strip()
        link_url = str(request.form.get("link_url", "")).strip()
        image_file = request.files.get("image")

        if len(title) < 3:
            return render_template(
                "admin_announcements.html",
                announcements=load_announcements(),
                error="Title must be at least 3 characters.",
            )
        if len(message) < 5:
            return render_template(
                "admin_announcements.html",
                announcements=load_announcements(),
                error="Message must be at least 5 characters.",
            )

        image_url = ""
        if image_file and image_file.filename:
            image_url = save_uploaded_file(image_file, "announcements")

        db.execute(
            """
            INSERT INTO announcements (title, message, image_url, link_url)
            VALUES (?, ?, ?, ?)
            """,
            (title, message, image_url, link_url),
        )
        db.commit()
        return redirect(url_for("admin_announcements"))

    return render_template(
        "admin_announcements.html",
        announcements=load_announcements(),
        error=None,
    )


@app.route("/admin/courses", methods=["GET", "POST"])
@admin_required
def admin_courses():
    db = get_db()

    def load_courses():
        return db.execute(
            """
            SELECT id, heading, title, creator_name, is_featured, category,
                   level, course_type, duration, price, created_at
            FROM courses
            ORDER BY id DESC
            """
        ).fetchall()

    if request.method == "POST":
        heading = str(request.form.get("heading", "")).strip()
        title = str(request.form.get("title", "")).strip()
        creator_name = str(request.form.get("creator_name", "")).strip()
        is_featured = 1 if request.form.get("is_featured") == "on" else 0
        category = str(request.form.get("category", "")).strip()
        level = str(request.form.get("level", "")).strip()
        course_type = str(request.form.get("course_type", "video")).strip().lower()
        duration = str(request.form.get("duration", "")).strip()
        price_value = str(request.form.get("price", "")).strip()
        description = str(request.form.get("description", "")).strip()
        details = str(request.form.get("details", "")).strip()
        cover_file = request.files.get("cover_image")
        lesson_names = request.form.getlist("lesson_name[]")
        lesson_descriptions = request.form.getlist("lesson_description[]")
        lesson_durations = request.form.getlist("lesson_duration[]")
        lesson_media_types = request.form.getlist("lesson_media_type[]")
        lesson_media_files = request.files.getlist("lesson_media_file[]")
        lesson_thumbnail_files = request.files.getlist("lesson_thumbnail_file[]")

        if not heading or not title or not creator_name:
            return render_template(
                "admin_courses.html",
                courses=load_courses(),
                error="Heading, title and creator name are required.",
            )
        if course_type not in {"video", "audio", "pdf"}:
            course_type = "video"
        try:
            price = int(price_value or "0")
        except ValueError:
            return render_template(
                "admin_courses.html",
                courses=load_courses(),
                error="Price must be a number.",
            )
        cover_path = ""
        if cover_file and cover_file.filename:
            cover_path = save_uploaded_file(cover_file, "courses")

        cursor = db.execute(
            """
            INSERT INTO courses (
                heading,
                title,
                creator_name,
                is_featured,
                category,
                level,
                course_type,
                duration,
                price,
                cover_image,
                description,
                details
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                heading,
                title,
                creator_name,
                is_featured,
                category,
                level,
                course_type,
                duration,
                price,
                cover_path,
                description,
                details,
            ),
        )
        course_id = cursor.lastrowid

        for (
            lesson_name,
            lesson_description,
            lesson_duration,
            lesson_media_type,
            lesson_media_file,
            lesson_thumbnail_file,
        ) in zip_longest(
            lesson_names,
            lesson_descriptions,
            lesson_durations,
            lesson_media_types,
            lesson_media_files,
            lesson_thumbnail_files,
            fillvalue="",
        ):
            lesson_name = str(lesson_name or "").strip()
            lesson_description = str(lesson_description or "").strip()
            lesson_duration = str(lesson_duration or "").strip()
            lesson_media_type = str(lesson_media_type or "video").strip().lower()

            if not lesson_name:
                continue
            if lesson_media_type not in {"video", "audio", "pdf"}:
                lesson_media_type = "video"

            media_url, stream_kind = store_lesson_media(
                lesson_media_file,
                lesson_media_type,
            )
            thumbnail_url = save_uploaded_file(
                lesson_thumbnail_file,
                "lesson-thumbnails",
            )
            video_url = media_url if lesson_media_type == "video" else ""
            audio_url = media_url if lesson_media_type == "audio" else ""

            db.execute(
                """
                INSERT INTO lessons (
                    course_id, name, description, duration, media_type,
                    media_url, video_url, audio_url, thumbnail_url, stream_kind
                )
                VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                """,
                (
                    course_id,
                    lesson_name,
                    lesson_description,
                    lesson_duration,
                    lesson_media_type,
                    media_url,
                    video_url,
                    audio_url,
                    thumbnail_url,
                    stream_kind,
                ),
            )
        db.commit()
        return redirect(url_for("admin_courses"))

    courses = load_courses()
    return render_template("admin_courses.html", courses=courses, error=None)


@app.get("/admin/courses/<int:course_id>")
@admin_required
def admin_course_detail(course_id: int):
    db = get_db()
    course = db.execute(
        """
        SELECT id, heading, title, creator_name, category, level, course_type,
               duration, price, cover_image, description, details, created_at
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
        """
        SELECT id, title, course_type
        FROM courses
        WHERE id = ?
        """,
        (course_id,),
    ).fetchone()
    if course is None:
        return redirect(url_for("admin_courses"))
    if request.method == "POST":
        name = str(request.form.get("name", "")).strip()
        description = str(request.form.get("description", "")).strip()
        duration = str(request.form.get("duration", "")).strip()
        media_type = str(
            request.form.get("media_type", course["course_type"])
        ).strip().lower()
        media_file = request.files.get("media_file")
        thumbnail_file = request.files.get("thumbnail_image")

        if media_type not in {"video", "audio", "pdf"}:
            media_type = course["course_type"]

        media_url, stream_kind = store_lesson_media(media_file, media_type)
        thumbnail_url = save_uploaded_file(thumbnail_file, "lesson-thumbnails")
        video_url = media_url if media_type == "video" else ""
        audio_url = media_url if media_type == "audio" else ""

        if not name or not media_url:
            lessons = db.execute(
                """
                SELECT name, description, duration, media_type, media_url,
                       video_url, audio_url, thumbnail_url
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
                error="Lesson name and media file are required.",
            )

        db.execute(
            """
            INSERT INTO lessons (
                course_id, name, description, duration, media_type, media_url,
                video_url, audio_url, thumbnail_url, stream_kind
            )
            VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
            """,
            (
                course_id,
                name,
                description,
                duration,
                media_type,
                media_url,
                video_url,
                audio_url,
                thumbnail_url,
                stream_kind,
            ),
        )
        db.commit()
        return redirect(url_for("admin_course_lessons", course_id=course_id))

    lessons = db.execute(
        """
        SELECT name, description, duration, media_type, media_url, video_url,
               audio_url, thumbnail_url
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
        SELECT id, heading, title, creator_name, is_featured, category, level,
               course_type, duration, price, cover_image, description, details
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
                "creator_name": row["creator_name"],
                "is_featured": bool(row["is_featured"]),
                "category": row["category"],
                "level": row["level"],
                "course_type": row["course_type"],
                "duration": row["duration"],
                "price": row["price"],
                "cover_image": row["cover_image"],
                "description": row["description"],
                "details": row["details"],
            }
            for row in courses
        ]
    }, 200


@app.get("/api/announcements")
def api_announcements() -> tuple[dict[str, object], int]:
    announcements = get_db().execute(
        """
        SELECT id, title, message, image_url, link_url, created_at
        FROM announcements
        ORDER BY id DESC
        """
    ).fetchall()
    return {
        "announcements": [
            announcement_payload(announcement) for announcement in announcements
        ]
    }, 200


@app.get("/api/courses/<int:course_id>")
def api_course_detail(course_id: int) -> tuple[dict[str, object], int]:
    course = get_db().execute(
        """
        SELECT id, heading, title, creator_name, is_featured, category, level,
               course_type, duration, price, cover_image, description, details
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
            "creator_name": course["creator_name"],
            "is_featured": bool(course["is_featured"]),
            "category": course["category"],
            "level": course["level"],
            "course_type": course["course_type"],
            "duration": course["duration"],
            "price": course["price"],
            "cover_image": course["cover_image"],
            "description": course["description"],
            "details": course["details"],
        }
    }, 200


@app.get("/api/courses/<int:course_id>/lessons")
def api_course_lessons(course_id: int) -> tuple[dict[str, object], int]:
    lessons = get_db().execute(
        """
        SELECT id, name, description, duration, media_type, media_url,
               video_url, audio_url, thumbnail_url, stream_kind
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
                "media_type": row["media_type"],
                "media_url": build_signed_media_url(
                    row["id"],
                    lesson_media_url(row),
                ),
                "video_url": build_signed_media_url(
                    row["id"],
                    row["video_url"],
                )
                if row["video_url"]
                else "",
                "audio_url": build_signed_media_url(
                    row["id"],
                    row["audio_url"],
                )
                if row["audio_url"]
                else "",
                "thumbnail_url": row["thumbnail_url"],
                "stream_kind": lesson_stream_kind(row),
            }
            for row in lessons
        ]
    }, 200


@app.get("/api/lessons/<int:lesson_id>/media")
def signed_lesson_media(lesson_id: int):
    path = str(request.args.get("path", "")).strip()
    expires = str(request.args.get("expires", "")).strip()
    signature = str(request.args.get("signature", "")).strip()

    if not path or not expires or not signature:
        abort(403)

    if not validate_signed_media_path(path, expires, signature):
        abort(403)

    if path.startswith("http://") or path.startswith("https://"):
        return redirect(path)

    file_path = resolve_local_media_path(path)
    if file_path is None or not file_path.exists():
        abort(404)

    if file_path.suffix.lower() == ".m3u8":
        lesson = get_db().execute(
            """
            SELECT id FROM lessons WHERE id = ?
            """,
            (lesson_id,),
        ).fetchone()
        if lesson is None:
            abort(404)
        manifest = rewrite_hls_manifest(file_path, lesson_id)
        return Response(
            manifest,
            mimetype="application/vnd.apple.mpegurl",
            headers={
                "Cache-Control": "no-store, no-cache, must-revalidate",
            },
        )

    guessed_type = mimetypes.guess_type(file_path.name)[0] or "application/octet-stream"
    return send_file(
        file_path,
        mimetype=guessed_type,
        as_attachment=False,
        conditional=True,
        max_age=0,
    )


init_db()


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=5000, debug=True)
