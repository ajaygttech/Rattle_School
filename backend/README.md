# Flask Backend

## Setup

```bash
cd /Users/mac/Desktop/RookAC/backend
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

Database file automatically create hoga:

```bash
/Users/mac/Desktop/RookAC/backend/rook_auth.db
```

## Endpoints

- `GET /health`
- `POST /auth/login`
- `POST /auth/register`
- `GET /auth/users`

## Demo Login

- Email: `demo@rookacademy.com`
- Password: `rook1234`

## Notes

- Registered users ab SQLite database me save honge
- App restart ya backend restart ke baad data rahega
- Password plain text me save nahi hota, hashed form me save hota hai
