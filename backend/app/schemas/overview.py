from pydantic import BaseModel


class OverviewResponse(BaseModel):
    active_experiments: int
    total_events: int
    total_flags: int
    total_simulations: int
    recent_simulations: list[dict]
