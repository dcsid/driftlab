from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.schemas.feature_flag import FeatureFlagCreate, FeatureFlagRead, FeatureFlagUpdate
from app.services.errors import ConflictError, NotFoundError
from app.services.feature_flag_service import FeatureFlagService

router = APIRouter(prefix="/flags", tags=["feature-flags"])


@router.get("", response_model=list[FeatureFlagRead])
def list_flags(db: Session = Depends(get_db)) -> list[FeatureFlagRead]:
    service = FeatureFlagService(db)
    return service.list_flags()


@router.post("", response_model=FeatureFlagRead, status_code=status.HTTP_201_CREATED)
def create_flag(payload: FeatureFlagCreate, db: Session = Depends(get_db)) -> FeatureFlagRead:
    service = FeatureFlagService(db)
    try:
        return service.create_flag(payload)
    except ConflictError as exc:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail=str(exc)) from exc


@router.put("/{flag_id}", response_model=FeatureFlagRead)
def update_flag(flag_id: int, payload: FeatureFlagUpdate, db: Session = Depends(get_db)) -> FeatureFlagRead:
    service = FeatureFlagService(db)
    try:
        return service.update_flag(flag_id, payload)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
