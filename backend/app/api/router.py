from fastapi import APIRouter

from app.api.routes import config, events, experiments, feature_flags, overview, simulations

api_router = APIRouter()
api_router.include_router(config.router)
api_router.include_router(events.router)
api_router.include_router(experiments.router)
api_router.include_router(feature_flags.router)
api_router.include_router(simulations.router)
api_router.include_router(overview.router)
