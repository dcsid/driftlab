from sqlalchemy.orm import Session

from app.core.config import settings
from app.models.event import Event
from app.schemas.event import EventIngestItem
from app.services.errors import ValidationError


class EventIngestionService:
    def __init__(self, db: Session):
        self.db = db

    def ingest(self, events: list[EventIngestItem]) -> int:
        if len(events) > settings.event_ingestion_batch_limit:
            raise ValidationError(
                f"Batch size exceeds configured limit ({settings.event_ingestion_batch_limit})"
            )

        rows = [
            Event(
                user_id=item.user_id,
                event_name=item.event_name,
                timestamp=item.timestamp,
                properties_json=item.properties,
                experiment_context_json=item.experiment_context,
                platform=item.platform,
                app_version=item.app_version,
            )
            for item in events
        ]

        self.db.add_all(rows)
        self.db.commit()
        return len(rows)
