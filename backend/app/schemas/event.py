from __future__ import annotations

from datetime import datetime, timezone

from pydantic import BaseModel, Field


def utc_now() -> datetime:
    return datetime.now(timezone.utc)


class EventIngestItem(BaseModel):
    user_id: str
    event_name: str
    timestamp: datetime = Field(default_factory=utc_now)
    properties: dict = Field(default_factory=dict)
    experiment_context: dict | None = None
    platform: str | None = None
    app_version: str | None = None


class EventBatchIngestRequest(BaseModel):
    events: list[EventIngestItem] = Field(default_factory=list)


class EventIngestResponse(BaseModel):
    inserted_count: int
