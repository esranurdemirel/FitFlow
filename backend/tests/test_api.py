
import pytest
from fastapi.testclient import TestClient

import database
from main import app


@pytest.fixture
def client(tmp_path, monkeypatch):
    test_db = tmp_path / "test.db"
    monkeypatch.setattr(database, "DATABASE", str(test_db))

    with TestClient(app) as test_client:
        yield test_client


def test_health_check(client):
    response = client.get("/health")

    assert response.status_code == 200
    assert response.json()["status"] == "healthy"


def test_get_workouts(client):
    response = client.get("/workouts")

    assert response.status_code == 200
    assert isinstance(response.json(), list)


def test_create_workout(client):
    workout = {
        "name": "Test Workout",
        "rounds": 3,
        "exercises": [
            {
                "name": "Squat",
                "work_seconds": 40,
                "rest_seconds": 10
            }
        ]
    }

    response = client.post("/workouts", json=workout)

    assert response.status_code == 201
    assert response.json()["id"] is not None

    workouts = client.get("/workouts").json()

    assert len(workouts) == 1
    assert workouts[0]["name"] == "Test Workout"


def test_create_history(client):
    history = {
        "workout_name": "Test Workout",
        "rounds_completed": 3,
        "duration_seconds": 300
    }

    response = client.post("/history", json=history)

    assert response.status_code == 201
    assert response.json()["id"] is not None


def test_invalid_workout(client):
    workout = {
        "name": "Invalid Workout",
        "rounds": 0,
        "exercises": []
    }

    response = client.post("/workouts", json=workout)

    assert response.status_code == 422
