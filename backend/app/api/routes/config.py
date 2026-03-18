from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from app.api.deps import get_db
from app.schemas.config import ClientConfigResponse
from app.services.config_service import ConfigService

router = APIRouter(prefix="/config", tags=["config"])


@router.get("", response_model=ClientConfigResponse)
def get_config(db: Session = Depends(get_db)) -> ClientConfigResponse:
    service = ConfigService(db)
    return service.get_client_config()
