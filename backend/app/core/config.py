from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file='.env', extra='ignore')

    APP_NAME: str = 'WallpaperAI Backend'
    DATABASE_URL: str = 'postgresql+psycopg2://wallpaper:wallpaper@localhost:5432/wallpaper_ai'
    JWT_SECRET: str = 'change-me'
    REDIS_URL: str = 'redis://localhost:6379/0'


settings = Settings()
