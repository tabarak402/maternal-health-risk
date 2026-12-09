from functools import lru_cache
from pathlib import Path

from pydantic import Field
from pydantic_settings import BaseSettings, SettingsConfigDict

BACKEND_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_MODEL_DIR = BACKEND_ROOT.parent / "ml" / "artifacts"


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", env_file_encoding="utf-8", extra="ignore")

    app_name: str = "Maternal Health Risk API"
    environment: str = "development"
    database_url: str = f"sqlite:///{BACKEND_ROOT / 'mhr.db'}"

    jwt_secret: str = Field(default="change-me-in-production", min_length=16)
    jwt_algorithm: str = "HS256"
    access_token_expire_minutes: int = 60 * 24

    model_dir: Path = DEFAULT_MODEL_DIR
    active_model: str = "ann"
    explain_predictions: bool = True

    cors_origins: list[str] = ["*"]


@lru_cache
def get_settings() -> Settings:
    return Settings()
