from sqlalchemy import select
from sqlalchemy.orm import Session

from app.models.event import Event


class EventRepository:
    @staticmethod
    def list_all(db: Session) -> list[Event]:
        statement = select(Event)
        return list(db.scalars(statement).all())

    @staticmethod
    def count(db: Session) -> int:
        return db.query(Event).count()
