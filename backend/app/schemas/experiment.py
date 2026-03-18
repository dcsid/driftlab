from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field

from app.models.experiment import ExperimentStatus


class ExperimentVariantBase(BaseModel):
    key: str
    name: str
    weight: float = Field(default=1.0, gt=0)
    config_payload_json: dict | None = None


class ExperimentVariantCreate(ExperimentVariantBase):
    pass


class ExperimentVariantRead(ExperimentVariantBase):
    id: int
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)


class ExperimentBase(BaseModel):
    key: str
    name: str
    description: str | None = None
    status: ExperimentStatus = ExperimentStatus.DRAFT
    rollout_percentage: float = Field(default=100.0, ge=0, le=100)
    primary_metric: str
    targeting_rules_json: dict | None = None


class ExperimentCreate(ExperimentBase):
    variants: list[ExperimentVariantCreate]


class ExperimentUpdate(BaseModel):
    name: str | None = None
    description: str | None = None
    rollout_percentage: float | None = Field(default=None, ge=0, le=100)
    primary_metric: str | None = None
    targeting_rules_json: dict | None = None
    variants: list[ExperimentVariantCreate] | None = None


class ExperimentStatusUpdate(BaseModel):
    status: ExperimentStatus


class ExperimentRead(ExperimentBase):
    id: int
    variants: list[ExperimentVariantRead]
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
