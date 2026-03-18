from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel


class ClientConfigVariant(BaseModel):
    key: str
    weight: float
    config_payload_json: dict | None = None


class ClientConfigExperiment(BaseModel):
    key: str
    status: str
    rollout_percentage: float
    primary_metric: str
    targeting_rules_json: dict | None = None
    variants: list[ClientConfigVariant]


class ClientConfigFlag(BaseModel):
    key: str
    enabled: bool
    payload_json: dict | None = None


class ClientConfigResponse(BaseModel):
    flags: list[ClientConfigFlag]
    experiments: list[ClientConfigExperiment]
    config_version: str
    generated_at: datetime
    cache_ttl_seconds: int
