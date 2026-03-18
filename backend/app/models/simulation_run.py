from __future__ import annotations

from enum import Enum

from sqlalchemy import Enum as SqlEnum
from sqlalchemy import Integer, String
from sqlalchemy import JSON
from sqlalchemy.orm import Mapped, mapped_column

from app.models.base import Base, TimestampMixin


class SimulationRunStatus(str, Enum):
    RUNNING = "running"
    COMPLETED = "completed"
    FAILED = "failed"


class SimulationRun(TimestampMixin, Base):
    __tablename__ = "simulation_runs"

    id: Mapped[int] = mapped_column(Integer, primary_key=True, index=True)
    name: Mapped[str] = mapped_column(String(255), nullable=False)
    parameters_json: Mapped[dict] = mapped_column(JSON, nullable=True)
    status: Mapped[SimulationRunStatus] = mapped_column(
        SqlEnum(SimulationRunStatus, name="simulation_run_status"),
        nullable=False,
        default=SimulationRunStatus.RUNNING,
    )
    summary_json: Mapped[dict] = mapped_column(JSON, nullable=True)
