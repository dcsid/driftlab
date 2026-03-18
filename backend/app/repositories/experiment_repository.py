from __future__ import annotations

from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.models.experiment import Experiment


class ExperimentRepository:
    @staticmethod
    def list(db: Session) -> list[Experiment]:
        statement = select(Experiment).options(joinedload(Experiment.variants)).order_by(Experiment.id.desc())
        return list(db.scalars(statement).unique().all())

    @staticmethod
    def get(db: Session, experiment_id: int) -> Experiment | None:
        statement = (
            select(Experiment)
            .where(Experiment.id == experiment_id)
            .options(joinedload(Experiment.variants))
        )
        return db.scalars(statement).unique().first()

    @staticmethod
    def get_by_key(db: Session, key: str) -> Experiment | None:
        statement = (
            select(Experiment)
            .where(Experiment.key == key)
            .options(joinedload(Experiment.variants))
        )
        return db.scalars(statement).unique().first()
