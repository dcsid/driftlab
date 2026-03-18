from app.models.experiment import Experiment, ExperimentStatus
from app.models.variant import ExperimentVariant


def test_simulation_run_generates_summary(client, db_session):
    experiment = Experiment(
        key="premium_prompt_visibility",
        name="Premium Prompt",
        status=ExperimentStatus.ACTIVE,
        rollout_percentage=100,
        primary_metric="premium_prompt_clicked",
    )
    experiment.variants = [
        ExperimentVariant(key="A", name="Hidden", weight=1),
        ExperimentVariant(key="B", name="Visible", weight=1),
    ]

    db_session.add(experiment)
    db_session.commit()
    db_session.refresh(experiment)

    payload = {
        "name": "smoke-sim",
        "experiment_id": experiment.id,
        "number_of_users": 50,
        "sessions_per_user": 1,
        "variant_conversion_probabilities": {"A": 0.2, "B": 0.5},
        "event_probabilities": {"button_clicked": 0.3},
        "seed": 7,
    }

    response = client.post("/api/v1/simulations/run", json=payload)
    assert response.status_code == 201

    data = response.json()
    assert data["status"] == "completed"
    assert data["summary_json"]["users_assigned"] > 0
    assert data["summary_json"]["events_generated"] > 0
