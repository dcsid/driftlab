import hashlib
import json
from datetime import datetime, timezone

from sqlalchemy import select
from sqlalchemy.orm import Session, joinedload

from app.core.config import settings
from app.models.experiment import Experiment, ExperimentStatus
from app.models.feature_flag import FeatureFlag
from app.schemas.config import (
    ClientConfigExperiment,
    ClientConfigFlag,
    ClientConfigResponse,
    ClientConfigVariant,
)


class ConfigService:
    def __init__(self, db: Session):
        self.db = db

    def get_client_config(self) -> ClientConfigResponse:
        flags = list(self.db.scalars(select(FeatureFlag).order_by(FeatureFlag.key)).all())
        experiments = list(
            self.db.scalars(
                select(Experiment)
                .where(Experiment.status == ExperimentStatus.ACTIVE)
                .options(joinedload(Experiment.variants))
                .order_by(Experiment.key)
            )
            .unique()
            .all()
        )

        config_payload = {
            "flags": [
                {"key": flag.key, "enabled": flag.enabled, "payload": flag.payload_json}
                for flag in flags
            ],
            "experiments": [
                {
                    "key": exp.key,
                    "status": exp.status.value,
                    "rollout": exp.rollout_percentage,
                    "primary_metric": exp.primary_metric,
                    "variants": [
                        {
                            "key": variant.key,
                            "weight": variant.weight,
                            "payload": variant.config_payload_json,
                        }
                        for variant in exp.variants
                    ],
                }
                for exp in experiments
            ],
        }

        serialized = json.dumps(config_payload, sort_keys=True).encode("utf-8")
        config_version = hashlib.sha256(serialized).hexdigest()[:16]

        return ClientConfigResponse(
            flags=[
                ClientConfigFlag(
                    key=flag.key,
                    enabled=flag.enabled,
                    payload_json=flag.payload_json,
                )
                for flag in flags
            ],
            experiments=[
                ClientConfigExperiment(
                    key=exp.key,
                    status=exp.status.value,
                    rollout_percentage=exp.rollout_percentage,
                    primary_metric=exp.primary_metric,
                    targeting_rules_json=exp.targeting_rules_json,
                    variants=[
                        ClientConfigVariant(
                            key=variant.key,
                            weight=variant.weight,
                            config_payload_json=variant.config_payload_json,
                        )
                        for variant in exp.variants
                    ],
                )
                for exp in experiments
            ],
            config_version=config_version,
            generated_at=datetime.now(timezone.utc),
            cache_ttl_seconds=settings.config_cache_ttl_seconds,
        )
