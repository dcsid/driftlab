from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.schemas.event import EventBatchIngestRequest, EventIngestResponse
from app.services.errors import ValidationError
from app.services.event_ingestion_service import EventIngestionService

router = APIRouter(prefix="/events", tags=["events"])


@router.post("", response_model=EventIngestResponse, status_code=status.HTTP_201_CREATED)
def ingest_events(
    payload: EventBatchIngestRequest,
    db: Session = Depends(get_db),
) -> EventIngestResponse:
    if not payload.events:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="No events provided")

    service = EventIngestionService(db)
    try:
        inserted = service.ingest(payload.events)
    except ValidationError as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=str(exc)) from exc

    return EventIngestResponse(inserted_count=inserted)
