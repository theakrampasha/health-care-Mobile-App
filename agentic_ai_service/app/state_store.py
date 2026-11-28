import json
from typing import Any
import redis
from .config import settings


class StateStore:
    """Persistent conversation state using Redis with in-memory fallback."""

    def __init__(self) -> None:
        self._memory: dict[str, dict[str, Any]] = {}
        self._redis = None
        try:
            client = redis.from_url(settings.redis_url, decode_responses=True)
            client.ping()
            self._redis = client
        except Exception:
            self._redis = None

    def get(self, session_id: str) -> dict[str, Any]:
        if self._redis is not None:
            raw = self._redis.get(f"mc:session:{session_id}")
            if raw:
                return json.loads(raw)
        return self._memory.get(session_id, {
            "history": [],
            "human_takeover": False,
            "pending_doctor": None,
            "pending_slot": None,
        })

    def save(self, session_id: str, state: dict[str, Any]) -> None:
        if self._redis is not None:
            self._redis.setex(f"mc:session:{session_id}", 86400, json.dumps(state))
        else:
            self._memory[session_id] = state
