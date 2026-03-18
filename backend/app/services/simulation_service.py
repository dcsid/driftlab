import random
from collections import defaultdict
from datetime import datetime, timedelta, timezone

from sqlalchemy.orm import Session

from app.analytics.assignment import deterministic_assignment
from app.models.event import Event
from app.models.simulation_run import SimulationRun, SimulationRunStatus
from app.repositories.experiment_repository import ExperimentRepository
from app.repositories.simulation_repository import SimulationRepository
from app.schemas.simulation import SimulationRunRequest
from app.services.errors import NotFoundError


class SimulationService:
    def __init__(self, db: Session):
        self.db = db

    def list_runs(self) -> list[SimulationRun]:
        return SimulationRepository.list(self.db)

    def get_run(self, simulation_id: int) -> SimulationRun:
        simulation = SimulationRepository.get(self.db, simulation_id)
        if not simulation:
            raise NotFoundError("Simulation run not found")
        return simulation

    def run(self, payload: SimulationRunRequest) -> SimulationRun:
        experiment = ExperimentRepository.get(self.db, payload.experiment_id)
        if not experiment:
            raise NotFoundError("Experiment for simulation not found")

        simulation = SimulationRun(
            name=payload.name,
            parameters_json=payload.model_dump(),
            status=SimulationRunStatus.RUNNING,
            summary_json=None,
        )
        self.db.add(simulation)
        self.db.commit()
        self.db.refresh(simulation)

        try:
            rng = random.Random(payload.seed)

            exposures: dict[str, int] = defaultdict(int)
            conversions: dict[str, int] = defaultdict(int)
            event_counts: dict[str, int] = defaultdict(int)
            events: list[Event] = []

            variant_weights = [(variant.key, variant.weight) for variant in experiment.variants]

            for idx in range(payload.number_of_users):
                user_id = f"sim_user_{simulation.id}_{idx}"
                variant_key = deterministic_assignment(
                    user_id=user_id,
                    experiment_key=experiment.key,
                    rollout_percentage=experiment.rollout_percentage,
                    variants=variant_weights,
                )
                if not variant_key:
                    continue

                exposures[variant_key] += 1
                context = {"assignments": {experiment.key: variant_key}, "source": "simulation"}

                base_time = datetime.now(timezone.utc) - timedelta(minutes=rng.randint(0, 120))
                events.append(
                    Event(
                        user_id=user_id,
                        event_name="session_started",
                        timestamp=base_time,
                        properties_json={"simulated": True},
                        experiment_context_json=context,
                        platform=payload.platform,
                        app_version=payload.app_version,
                    )
                )
                event_counts[variant_key] += 1

                for session in range(payload.sessions_per_user):
                    session_time = base_time + timedelta(minutes=session * 5)
                    for event_name, probability in payload.event_probabilities.items():
                        if rng.random() <= max(0.0, min(1.0, probability)):
                            events.append(
                                Event(
                                    user_id=user_id,
                                    event_name=event_name,
                                    timestamp=session_time,
                                    properties_json={"simulated": True},
                                    experiment_context_json=context,
                                    platform=payload.platform,
                                    app_version=payload.app_version,
                                )
                            )
                            event_counts[variant_key] += 1

                conversion_probability = payload.variant_conversion_probabilities.get(variant_key, 0.25)
                if rng.random() <= max(0.0, min(1.0, conversion_probability)):
                    events.append(
                        Event(
                            user_id=user_id,
                            event_name=experiment.primary_metric,
                            timestamp=base_time + timedelta(minutes=3),
                            properties_json={"simulated": True, "conversion": True},
                            experiment_context_json=context,
                            platform=payload.platform,
                            app_version=payload.app_version,
                        )
                    )
                    event_counts[variant_key] += 1
                    conversions[variant_key] += 1

            self.db.add_all(events)

            summary = {
                "experiment_key": experiment.key,
                "users_requested": payload.number_of_users,
                "users_assigned": sum(exposures.values()),
                "events_generated": len(events),
                "variants": {
                    key: {
                        "users": exposures[key],
                        "events": event_counts[key],
                        "conversions": conversions[key],
                        "conversion_rate": (conversions[key] / exposures[key]) if exposures[key] else 0.0,
                    }
                    for key in {variant.key for variant in experiment.variants}
                },
            }

            simulation.status = SimulationRunStatus.COMPLETED
            simulation.summary_json = summary
            self.db.add(simulation)
            self.db.commit()
            self.db.refresh(simulation)
            return simulation
        except Exception as exc:
            simulation.status = SimulationRunStatus.FAILED
            simulation.summary_json = {"error": str(exc)}
            self.db.add(simulation)
            self.db.commit()
            self.db.refresh(simulation)
            return simulation
