from flask import Blueprint, jsonify, render_template, request
from sqlalchemy import text

from . import db
from .models import Note

bp = Blueprint("main", __name__)


@bp.get("/")
def index():
    return render_template("index.html")


@bp.get("/health")
def health():
    """Liveness + DB check. Used later by Docker, the pipeline and monitoring."""
    try:
        db.session.execute(text("SELECT 1"))
    except Exception:
        return jsonify(status="unhealthy", database="down"), 503
    return jsonify(status="ok", database="up")


@bp.get("/api/notes")
def list_notes():
    notes = Note.query.order_by(Note.created_at.desc()).all()
    return jsonify([n.to_dict() for n in notes])


@bp.post("/api/notes")
def create_note():
    data = request.get_json(silent=True) or {}
    title = (data.get("title") or "").strip()
    if not title or len(title) > 120:
        return jsonify(error="title is required (max 120 chars)"), 400

    note = Note(title=title, body=(data.get("body") or "").strip())
    db.session.add(note)
    db.session.commit()
    return jsonify(note.to_dict()), 201
