from __future__ import annotations

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.simulation_run import SimulationRun


class SimulationRepository:
    @staticmethod
    def list(db: Session) -> list[SimulationRun]:
        statement = select(SimulationRun).order_by(SimulationRun.id.desc())
        return list(db.scalars(statement).all())

    @staticmethod
    def get(db: Session, simulation_id: int) -> SimulationRun | None:
        statement = select(SimulationRun).where(SimulationRun.id == simulation_id)
        return db.scalars(statement).first()
