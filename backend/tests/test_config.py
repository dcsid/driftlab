from app.models.experiment import Experiment, ExperimentStatus
from app.models.feature_flag import FeatureFlag
from app.models.variant import ExperimentVariant


def test_config_endpoint_returns_flags_and_active_experiments(client, db_session):
    flag = FeatureFlag(key="test_flag", name="Test Flag", enabled=True)
    experiment = Experiment(
        key="test_exp",
        name="Test Experiment",
        status=ExperimentStatus.ACTIVE,
        rollout_percentage=50,
        primary_metric="converted",
    )
    experiment.variants = [
        ExperimentVariant(key="A", name="Control", weight=1),
        ExperimentVariant(key="B", name="Treatment", weight=1),
    ]

    db_session.add(flag)
    db_session.add(experiment)
    db_session.commit()

    response = client.get("/api/v1/config")

    assert response.status_code == 200
    data = response.json()
    assert any(item["key"] == "test_flag" for item in data["flags"])
    assert any(item["key"] == "test_exp" for item in data["experiments"])
    assert data["cache_ttl_seconds"] > 0
