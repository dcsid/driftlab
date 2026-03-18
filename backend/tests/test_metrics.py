from datetime import datetime, timezone

from app.models.event import Event
from app.models.experiment import Experiment, ExperimentStatus
from app.models.variant import ExperimentVariant


def test_experiment_metrics_calculation(client, db_session):
    experiment = Experiment(
        key="onboarding_flow",
        name="Onboarding",
        status=ExperimentStatus.ACTIVE,
        rollout_percentage=100,
        primary_metric="onboarding_completed",
    )
    experiment.variants = [
        ExperimentVariant(key="A", name="Short", weight=1),
        ExperimentVariant(key="B", name="Guided", weight=1),
    ]
    db_session.add(experiment)
    db_session.commit()
    db_session.refresh(experiment)

    events = [
        Event(
            user_id="u1",
            event_name="session_started",
            timestamp=datetime.now(timezone.utc),
            experiment_context_json={"assignments": {"onboarding_flow": "A"}},
        ),
        Event(
            user_id="u1",
            event_name="onboarding_completed",
            timestamp=datetime.now(timezone.utc),
            experiment_context_json={"assignments": {"onboarding_flow": "A"}},
        ),
        Event(
            user_id="u2",
            event_name="session_started",
            timestamp=datetime.now(timezone.utc),
            experiment_context_json={"assignments": {"onboarding_flow": "B"}},
        ),
    ]

    db_session.add_all(events)
    db_session.commit()

    response = client.get(f"/api/v1/experiments/{experiment.id}/metrics")
    assert response.status_code == 200

    data = response.json()
    assert data["experiment_key"] == "onboarding_flow"
    assert len(data["variants"]) == 2

    by_key = {item["variant_key"]: item for item in data["variants"]}
    assert by_key["A"]["conversion_rate"] == 1.0
    assert by_key["B"]["conversion_rate"] == 0.0
