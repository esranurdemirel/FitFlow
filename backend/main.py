import json

from contextlib import asynccontextmanager
from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware

from database import get_connection, init_db
from models import WorkoutCreate, HistoryCreate
from prometheus_fastapi_instrumentator import Instrumentator

@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    yield


app = FastAPI(
    title="FitFlow API",
    description="Workout and interval timer backend",
    version="1.0.0",
    lifespan=lifespan
)
Instrumentator().instrument(app).expose(app)


app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/health")
def health_check():
    return {
        "status": "healthy",
        "application": "FitFlow API"
    }


@app.get("/workouts")
def get_workouts():
    conn = get_connection()

    rows = conn.execute(
        "SELECT * FROM workouts ORDER BY id DESC"
    ).fetchall()

    conn.close()

    result = []

    for row in rows:
        workout = dict(row)
        workout["exercises"] = json.loads(workout["exercises"])
        result.append(workout)

    return result


@app.post("/workouts", status_code=201)
def create_workout(workout: WorkoutCreate):
    conn = get_connection()

    cursor = conn.execute(
        """
        INSERT INTO workouts (name, rounds, exercises)
        VALUES (?, ?, ?)
        """,
        (
            workout.name,
            workout.rounds,
            json.dumps(
                [exercise.model_dump() for exercise in workout.exercises]
            )
        )
    )

    conn.commit()
    workout_id = cursor.lastrowid
    conn.close()

    return {
        "message": "Workout created successfully",
        "id": workout_id
    }


@app.post("/history", status_code=201)
def create_history(record: HistoryCreate):
    conn = get_connection()

    cursor = conn.execute(
        """
        INSERT INTO history (
            workout_name,
            rounds_completed,
            duration_seconds
        )
        VALUES (?, ?, ?)
        """,
        (
            record.workout_name,
            record.rounds_completed,
            record.duration_seconds
        )
    )

    conn.commit()
    record_id = cursor.lastrowid
    conn.close()

    return {
        "message": "Workout history saved successfully",
        "id": record_id
    }