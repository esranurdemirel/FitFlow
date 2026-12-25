
import json
import logging
import sys

from contextlib import asynccontextmanager
from datetime import datetime, timezone

from fastapi import FastAPI, HTTPException
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse

from database import get_connection, init_db
from models import WorkoutCreate, HistoryCreate
from prometheus_fastapi_instrumentator import Instrumentator


# JSON logging configuration
class JSONFormatter(logging.Formatter):
    def format(self, record):
        log_data = {
            "timestamp": datetime.now(timezone.utc).isoformat(),
            "level": record.levelname,
            "logger": record.name,
            "message": record.getMessage()
        }

        if record.exc_info:
            log_data["exception"] = self.formatException(
                record.exc_info
            )

        return json.dumps(log_data, ensure_ascii=False)


handler = logging.StreamHandler(sys.stdout)
handler.setFormatter(JSONFormatter())

logger = logging.getLogger("fitflow")
logger.setLevel(logging.INFO)
logger.handlers.clear()
logger.addHandler(handler)
logger.propagate = False


@asynccontextmanager
async def lifespan(app: FastAPI):
    init_db()
    logger.info("FitFlow API started")
    yield
    logger.info("FitFlow API stopped")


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


# Log invalid request data
@app.exception_handler(RequestValidationError)
async def validation_exception_handler(request, exc):
    logger.warning(
        "Invalid API request",
        extra={}
    )

    return JSONResponse(
        status_code=422,
        content={"detail": exc.errors()}
    )


# Log unexpected server errors
@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    logger.exception("Unexpected server error")

    return JSONResponse(
        status_code=500,
        content={"detail": "Internal server error"}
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

    logger.info(
        "Workout created successfully",
        extra={}
    )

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

    logger.info(
        "Workout history saved successfully",
        extra={}
    )

    return {
        "message": "Workout history saved successfully",
        "id": record_id
    }
