from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_port: int = 8000
    spring_boot_base_url: str = "http://localhost:8080/api/v1"
    redis_url: str = "redis://localhost:6379/0"
    qdrant_url: str = "http://localhost:6333"
    llm_provider: str = "deterministic"  # gemini | ollama | deterministic
    gemini_api_key: str = ""
    ollama_base_url: str = "http://localhost:11434"
    ollama_model: str = "llama3.2"

    model_config = {"env_file": ".env", "extra": "ignore"}


settings = Settings()
