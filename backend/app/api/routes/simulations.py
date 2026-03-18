from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.schemas.simulation import SimulationRunRead, SimulationRunRequest
from app.services.errors import NotFoundError
from app.services.simulation_service import SimulationService

router = APIRouter(prefix="/simulations", tags=["simulations"])


@router.post("/run", response_model=SimulationRunRead, status_code=status.HTTP_201_CREATED)
def run_simulation(payload: SimulationRunRequest, db: Session = Depends(get_db)) -> SimulationRunRead:
    service = SimulationService(db)
    try:
        return service.run(payload)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc


@router.get("", response_model=list[SimulationRunRead])
def list_simulations(db: Session = Depends(get_db)) -> list[SimulationRunRead]:
    service = SimulationService(db)
    return service.list_runs()


@router.get("/{simulation_id}", response_model=SimulationRunRead)
def get_simulation(simulation_id: int, db: Session = Depends(get_db)) -> SimulationRunRead:
    service = SimulationService(db)
    try:
        return service.get_run(simulation_id)
    except NotFoundError as exc:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail=str(exc)) from exc
