from typing import Any, Optional
from pydantic import BaseModel, Field


class ChatRequest(BaseModel):
    session_id: str = Field(..., min_length=1)
    hospital_id: int = 1
    patient_id: Optional[int] = None
    channel: str = "APP_CHAT"
    language: str = "English"
    message: str = Field(..., min_length=1, max_length=2000)
    auth_token: Optional[str] = None
    confirm_slot_id: Optional[int] = None
    confirm_doctor_id: Optional[int] = None


class ChatResponse(BaseModel):
    session_id: str
    hospital_id: int
    agent_used: str
    reply: str
    card_type: str = "none"  # none | doctor_recommendation | booking_confirmation | human_escalation
    doctor: Optional[dict[str, Any]] = None
    slots: list[dict[str, Any]] = Field(default_factory=list)
    booking: Optional[dict[str, Any]] = None
    escalated_to_human: bool = False
    requires_confirmation: bool = False
