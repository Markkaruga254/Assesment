# Notes app (DevOps assessment)

A small Flask and SQLAlchemy notes application. SQLite is used by default for local development; a SQLAlchemy connection URL can be supplied through `DATABASE_URL`.

## Approach

- Kept application creation in `create_app()` so configuration can be supplied when the app is initialized.
- Used SQLAlchemy for persistence and created the database tables during application initialization.
- Implemented a simple web interface and JSON endpoints for listing and creating notes.
- Added a health endpoint that checks database connectivity.
- Kept the local SQLite default while allowing the database connection to be changed through an environment variable.

## Run locally

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
cp .env.example .env
python run.py
```

The application is available at http://localhost:8000.

## Test

Run the tests from this directory:

```bash
python -m pytest -q
```

The test suite contains three tests. The `python -m pytest` form runs pytest through the active Python interpreter and avoids ambiguity about which environment's pytest executable is being used.

## Endpoints

- `GET /` - notes application UI.
- `GET /health` - application and database health check.
- `GET /api/notes` - list notes.
- `POST /api/notes` - create a note using a JSON body containing `title` and `body`.

## Challenges and verification

The application needed to work with a local SQLite database while also supporting an externally configured SQLAlchemy database URL. I verified the application with the automated test suite and used the health endpoint to check database connectivity. During testing, invoking pytest directly produced an environment-related import issue; running it as `python -m pytest` with the active interpreter succeeded.

## AI assistance

I used ChatGPT to reason through the Flask application structure, database configuration, endpoint behaviour and test approach, and to troubleshoot the test invocation issue. I ran the tests and checked the application behaviour myself rather than relying on the suggested changes without verification.
