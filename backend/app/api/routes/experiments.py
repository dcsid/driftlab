from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.schemas.experiment import (
    ExperimentCreate,
    ExperimentRead,
    ExperimentStatusUpdate,
    ExperimentUpdate,
)
from app.schemas.metrics import ExperimentMetricsResponse
from app.services.errors import ConflictError, NotFoundError
from app.services.experiment_service import ExperimentService

router = APIRouter(prefix="/experiments", tags=["experiments"])


@router.get("", response_model=list[ExperimentRead])
def list_experiments(db: Session = Depends(get_db)) -> list[ExperimentRead]:
    service = ExperimentService(db)
    return service.list_experiments()


@router.post("", response_model=ExperimentRead, status_code=status.HTTP_201_CREATED)
def create_experiment(payload: ExperimentCreate, db: Session = Depends(get_db)) -> ExperimentRead:
    service = ExperimentService(db)
    try:
        return service.create_experiment(payload)
    except ConflictError as exc:
        raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail=str(exc)) from exc


@router.get("/{experiment_id}", response_model=ExperimentRead)
def get_experiment(experiment_id: int, db: Session = Depends(get_db)) -> ExperimentRead:
    service = ExperimentService(db)
    try:
        return service.get_experiment(experiment_id)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc


@router.put("/{experiment_id}", response_model=ExperimentRead)
def update_experiment(
    experiment_id: int,
    payload: ExperimentUpdate,
    db: Session = Depends(get_db),
) -> ExperimentRead:
    service = ExperimentService(db)
    try:
        return service.update_experiment(experiment_id, payload)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc


@router.patch("/{experiment_id}/status", response_model=ExperimentRead)
def update_experiment_status(
    experiment_id: int,
    payload: ExperimentStatusUpdate,
    db: Session = Depends(get_db),
) -> ExperimentRead:
    service = ExperimentService(db)
    try:
        return service.update_status(experiment_id, payload)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc


@router.get("/{experiment_id}/metrics", response_model=ExperimentMetricsResponse)
def get_experiment_metrics(
    experiment_id: int,
    db: Session = Depends(get_db),
) -> ExperimentMetricsResponse:
    service = ExperimentService(db)
    try:
        return service.get_metrics(experiment_id)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
