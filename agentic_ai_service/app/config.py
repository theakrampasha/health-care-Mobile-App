from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    app_port: int = 8000
    spring_boot_base_url: str = "http://localhost:8080/api/v1"
    redis_url: str = "redis://localhost:6379/0"
    qdrant_url: str = "http://localhost:6333"
    llm_provider: str = "deterministic"
    gemini_api_key: str = ""
    ollama_base_url: str = "http://localhost:11434"
    ollama_model: str = "llama3.2"

    whatsapp_verify_token: str = "mediconnect_verify_token"
    whatsapp_app_secret: str = ""
    whatsapp_access_token: str = ""
    whatsapp_phone_number_id: str = ""

    telephony_provider: str = "exotel"
    call_recording_enabled: bool = False

    model_config = {"env_file": ".env", "extra": "ignore"}


settings = Settings()
