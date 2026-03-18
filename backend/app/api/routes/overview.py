from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.models.event import Event
from app.models.experiment import Experiment, ExperimentStatus
from app.models.feature_flag import FeatureFlag
from app.models.simulation_run import SimulationRun
from app.schemas.overview import OverviewResponse

router = APIRouter(prefix="/overview", tags=["overview"])


@router.get("", response_model=OverviewResponse)
def get_overview(db: Session = Depends(get_db)) -> OverviewResponse:
    active_experiments = db.scalar(
        select(func.count(Experiment.id)).where(Experiment.status == ExperimentStatus.ACTIVE)
    )
    total_events = db.scalar(select(func.count(Event.id)))
    total_flags = db.scalar(select(func.count(FeatureFlag.id)))
    total_simulations = db.scalar(select(func.count(SimulationRun.id)))

    recent_runs = list(
        db.scalars(select(SimulationRun).order_by(SimulationRun.id.desc()).limit(5)).all()
    )

    return OverviewResponse(
        active_experiments=active_experiments or 0,
        total_events=total_events or 0,
        total_flags=total_flags or 0,
        total_simulations=total_simulations or 0,
        recent_simulations=[
            {
                "id": run.id,
                "name": run.name,
                "status": run.status.value,
                "created_at": run.created_at.isoformat(),
            }
            for run in recent_runs
        ],
    )
