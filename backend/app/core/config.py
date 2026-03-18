from functools import lru_cache
from typing import Any

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    app_name: str = "DriftLab Control Plane"
    environment: str = "dev"
    api_v1_prefix: str = "/api/v1"
    database_url: str = "sqlite:///./driftlab.db"
    cors_origins: list[str] = ["http://localhost:3000"]
    config_cache_ttl_seconds: int = 300
    event_ingestion_batch_limit: int = 500

    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        case_sensitive=False,
        extra="ignore",
    )

    @field_validator("cors_origins", mode="before")
    @classmethod
    def parse_cors_origins(cls, value: Any) -> Any:
        if isinstance(value, str):
            return [item.strip() for item in value.split(",") if item.strip()]
        return value


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()
