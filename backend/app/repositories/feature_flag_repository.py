from __future__ import annotations

from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.feature_flag import FeatureFlag


class FeatureFlagRepository:
    @staticmethod
    def list(db: Session) -> list[FeatureFlag]:
        statement = select(FeatureFlag).order_by(FeatureFlag.id.desc())
        return list(db.scalars(statement).all())

    @staticmethod
    def get(db: Session, flag_id: int) -> FeatureFlag | None:
        statement = select(FeatureFlag).where(FeatureFlag.id == flag_id)
        return db.scalars(statement).first()

    @staticmethod
    def get_by_key(db: Session, key: str) -> FeatureFlag | None:
        statement = select(FeatureFlag).where(FeatureFlag.key == key)
        return db.scalars(statement).first()
