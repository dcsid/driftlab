from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel


class ConfidenceInterval(BaseModel):
    lower: float
    upper: float


class VariantMetrics(BaseModel):
    variant_key: str
    users: int
    events: int
    conversions: int
    conversion_rate: float
    lift_vs_control_percent: float | None = None
    confidence_interval: ConfidenceInterval
    p_value_vs_control: float | None = None


class ExperimentMetricsResponse(BaseModel):
    experiment_id: int
    experiment_key: str
    primary_metric: str
    generated_at: datetime
    total_users: int
    total_events: int
    control_variant: str
    variants: list[VariantMetrics]
