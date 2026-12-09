import pytest

from app import create_app


@pytest.fixture
def client():
    app = create_app("sqlite:///:memory:")
    return app.test_client()


def test_health(client):
    res = client.get("/health")
    assert res.status_code == 200
    assert res.get_json()["database"] == "up"


def test_create_and_list_note(client):
    res = client.post("/api/notes", json={"title": "hello", "body": "world"})
    assert res.status_code == 201
    notes = client.get("/api/notes").get_json()
    assert len(notes) == 1 and notes[0]["title"] == "hello"


def test_rejects_empty_title(client):
    res = client.post("/api/notes", json={"title": "  "})
    assert res.status_code == 400
