from sqlalchemy.orm import Session

from app.models.experiment import Experiment
from app.models.variant import ExperimentVariant
from app.repositories.experiment_repository import ExperimentRepository
from app.schemas.experiment import ExperimentCreate, ExperimentStatusUpdate, ExperimentUpdate
from app.schemas.metrics import ExperimentMetricsResponse
from app.services.errors import ConflictError, NotFoundError
from app.services.metrics_service import MetricsService


class ExperimentService:
    def __init__(self, db: Session):
        self.db = db
        self.metrics_service = MetricsService(db)

    def list_experiments(self) -> list[Experiment]:
        return ExperimentRepository.list(self.db)

    def get_experiment(self, experiment_id: int) -> Experiment:
        experiment = ExperimentRepository.get(self.db, experiment_id)
        if not experiment:
            raise NotFoundError("Experiment not found")
        return experiment

    def create_experiment(self, payload: ExperimentCreate) -> Experiment:
        if ExperimentRepository.get_by_key(self.db, payload.key):
            raise ConflictError(f"Experiment key '{payload.key}' already exists")

        experiment_data = payload.model_dump(exclude={"variants"})
        experiment = Experiment(**experiment_data)
        experiment.variants = [ExperimentVariant(**variant.model_dump()) for variant in payload.variants]

        self.db.add(experiment)
        self.db.commit()
        self.db.refresh(experiment)
        return self.get_experiment(experiment.id)

    def update_experiment(self, experiment_id: int, payload: ExperimentUpdate) -> Experiment:
        experiment = self.get_experiment(experiment_id)
        update_data = payload.model_dump(exclude_unset=True, exclude={"variants"})

        for key, value in update_data.items():
            setattr(experiment, key, value)

        if payload.variants is not None:
            experiment.variants.clear()
            for variant_payload in payload.variants:
                experiment.variants.append(ExperimentVariant(**variant_payload.model_dump()))

        self.db.add(experiment)
        self.db.commit()
        self.db.refresh(experiment)
        return self.get_experiment(experiment.id)

    def update_status(self, experiment_id: int, payload: ExperimentStatusUpdate) -> Experiment:
        experiment = self.get_experiment(experiment_id)
        experiment.status = payload.status
        self.db.add(experiment)
        self.db.commit()
        self.db.refresh(experiment)
        return self.get_experiment(experiment.id)

    def get_metrics(self, experiment_id: int) -> ExperimentMetricsResponse:
        experiment = self.get_experiment(experiment_id)
        return self.metrics_service.compute_for_experiment(experiment)
