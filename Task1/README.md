# Notes app (DevOps assessment)

Small Flask + SQLAlchemy app. Local default DB is SQLite; any SQLAlchemy URL works via `DATABASE_URL`.

## Run locally
    python3 -m venv .venv && source .venv/bin/activate
    pip install -r requirements.txt
    cp .env.example .env
    python run.py          # http://localhost:8000

## Test
    pytest -q

## Endpoints
- `GET /` UI
- `GET /health` liveness + DB check
- `GET /api/notes`, `POST /api/notes` (JSON: title, body)

<!-- TODO (write yourself): approach, challenges, time spent, AI usage for this task -->
