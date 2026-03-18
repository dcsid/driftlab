from __future__ import annotations

from datetime import datetime

from pydantic import BaseModel, ConfigDict


class FeatureFlagBase(BaseModel):
    key: str
    name: str
    description: str | None = None
    enabled: bool = False
    payload_json: dict | None = None


class FeatureFlagCreate(FeatureFlagBase):
    pass


class FeatureFlagUpdate(BaseModel):
    name: str | None = None
    description: str | None = None
    enabled: bool | None = None
    payload_json: dict | None = None


class FeatureFlagRead(FeatureFlagBase):
    id: int
    created_at: datetime
    updated_at: datetime

    model_config = ConfigDict(from_attributes=True)
