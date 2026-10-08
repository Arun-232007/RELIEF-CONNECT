"""
Central place for all environment/config values.
Everything else in the backend imports settings from here instead of
reading os.environ directly, so we only have one source of truth.
"""
from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    DATABASE_URL: str = "postgresql://postgres:postgres@localhost:5432/reliefconnect"
    SECRET_KEY: str = "change-this-to-a-long-random-string"
    ALGORITHM: str = "HS256"
    ACCESS_TOKEN_EXPIRE_MINUTES: int = 1440

    # Where uploaded request photos get saved (local disk for the hackathon --
    # swap for S3/Cloud Storage before any real deployment).
    UPLOAD_DIR: str = "uploads"
    MAX_UPLOAD_SIZE_MB: int = 8

    class Config:
        env_file = ".env"


settings = Settings()
