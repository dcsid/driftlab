from sqlalchemy.orm import Session

from app.models.feature_flag import FeatureFlag
from app.repositories.feature_flag_repository import FeatureFlagRepository
from app.schemas.feature_flag import FeatureFlagCreate, FeatureFlagUpdate
from app.services.errors import ConflictError, NotFoundError


class FeatureFlagService:
    def __init__(self, db: Session):
        self.db = db

    def list_flags(self) -> list[FeatureFlag]:
        return FeatureFlagRepository.list(self.db)

    def create_flag(self, payload: FeatureFlagCreate) -> FeatureFlag:
        if FeatureFlagRepository.get_by_key(self.db, payload.key):
            raise ConflictError(f"Feature flag key '{payload.key}' already exists")

        flag = FeatureFlag(**payload.model_dump())
        self.db.add(flag)
        self.db.commit()
        self.db.refresh(flag)
        return flag

    def update_flag(self, flag_id: int, payload: FeatureFlagUpdate) -> FeatureFlag:
        flag = FeatureFlagRepository.get(self.db, flag_id)
        if not flag:
            raise NotFoundError("Feature flag not found")

        update_data = payload.model_dump(exclude_unset=True)
        for key, value in update_data.items():
            setattr(flag, key, value)

        self.db.add(flag)
        self.db.commit()
        self.db.refresh(flag)
        return flag
