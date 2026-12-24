from pydantic import BaseModel, Field


class Exercise(BaseModel):
    name: str
    work_seconds: int = Field(gt=0)
    rest_seconds: int = Field(ge=0)


class WorkoutCreate(BaseModel):
    name: str
    rounds: int = Field(gt=0)
    exercises: list[Exercise]


class HistoryCreate(BaseModel):
    workout_name: str
    rounds_completed: int = Field(gt=0)
    duration_seconds: int = Field(ge=0)