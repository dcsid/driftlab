from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field

from app.models.simulation_run import SimulationRunStatus


class SimulationRunRequest(BaseModel):
    name: str = "demo-simulation"
    experiment_id: int
    number_of_users: int = Field(default=500, ge=1, le=50000)
    sessions_per_user: int = Field(default=2, ge=1, le=20)
    variant_conversion_probabilities: dict[str, float] = Field(default_factory=dict)
    event_probabilities: dict[str, float] = Field(default_factory=lambda: {"button_clicked": 0.3})
    platform: str = "android"
    app_version: str = "1.0.0"
    seed: int | None = None


class SimulationRunRead(BaseModel):
    id: int
    name: str
    parameters_json: dict | None
    status: SimulationRunStatus
    summary_json: dict | None
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
