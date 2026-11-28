import hashlib
import hmac
from typing import Any, Optional
from fastapi import APIRouter, Header, HTTPException, Query, Request
from pydantic import BaseModel, Field
from .config import settings


def create_channels_router(agent_graph, state_store) -> APIRouter:
    router = APIRouter(prefix="/api/v1", tags=["Omnichannel & Voice"])
    processed_message_ids: set[str] = set()

    class TelephonyTurnRequest(BaseModel):
        call_sid: str = Field(..., min_length=1)
        hospital_id: int = 1
        caller_phone: str
        transcript: str = ""
        language: str = "English"
        recording_consent: bool = False
        is_call_start: bool = False

    class VoiceTurnRequest(BaseModel):
        session_id: str = Field(..., min_length=1)
        hospital_id: int = 1
        patient_id: Optional[int] = None
        language: str = "English"
        transcript: str = Field(..., min_length=1)

    @router.get("/webhooks/whatsapp")
    def verify_whatsapp_webhook(
        hub_mode: str = Query(..., alias="hub.mode"),
        hub_verify_token: str = Query(..., alias="hub.verify_token"),
        hub_challenge: str = Query(..., alias="hub.challenge"),
    ):
        if hub_mode == "subscribe" and hub_verify_token == settings.whatsapp_verify_token:
            return int(hub_challenge) if hub_challenge.isdigit() else hub_challenge
        raise HTTPException(status_code=403, detail="Invalid WhatsApp verify token")

    @router.post("/webhooks/whatsapp")
    async def receive_whatsapp_webhook(
        request: Request,
        x_hub_signature_256: Optional[str] = Header(default=None),
    ):
        raw_body = await request.body()

        if settings.whatsapp_app_secret:
            if not x_hub_signature_256 or not x_hub_signature_256.startswith("sha256="):
                raise HTTPException(status_code=401, detail="Missing WhatsApp signature")
            expected = "sha256=" + hmac.new(
                settings.whatsapp_app_secret.encode("utf-8"),
                raw_body,
                hashlib.sha256,
            ).hexdigest()
            if not hmac.compare_digest(expected, x_hub_signature_256):
                raise HTTPException(status_code=401, detail="Invalid WhatsApp signature")

        payload: dict[str, Any] = await request.json()
        entries = payload.get("entry", [])
        responses = []

        for entry in entries:
            for change in entry.get("changes", []):
                value = change.get("value", {})
                for msg in value.get("messages", []):
                    msg_id = msg.get("id", "")
                    if msg_id in processed_message_ids:
                        responses.append({"message_id": msg_id, "status": "duplicate_ignored"})
                        continue
                    processed_message_ids.add(msg_id)

                    sender = msg.get("from", "unknown")
                    msg_type = msg.get("type", "text")
                    text_body = (
                        msg.get("text", {}).get("body", "")
                        if msg_type == "text"
                        else f"[Voice note received: {msg.get('audio', {}).get('id', 'audio')}]"
                    )

                    session_id = f"wa-{sender}"
                    session = state_store.get(session_id)
                    if session.get("human_takeover"):
                        responses.append({"message_id": msg_id, "status": "paused_human_takeover"})
                        continue

                    result = await agent_graph.ainvoke({
                        "session_id": session_id,
                        "hospital_id": 1,
                        "channel": "WHATSAPP",
                        "language": "English",
                        "message": text_body,
                    })
                    if result.get("escalated_to_human"):
                        session["human_takeover"] = True
                        state_store.save(session_id, session)

                    delivery_status = (
                        "ready_for_cloud_api"
                        if settings.whatsapp_access_token and settings.whatsapp_phone_number_id
                        else "credentials_not_configured"
                    )
                    responses.append({
                        "message_id": msg_id,
                        "agent_used": result.get("agent_used"),
                        "reply": result.get("reply"),
                        "delivery_status": delivery_status,
                    })

        return {"status": "processed", "results": responses}

    @router.post("/webhooks/telephony")
    async def handle_telephony_turn(req: TelephonyTurnRequest):
        disclosure = (
            "Hello, you are speaking with the MediConnect AI automated hospital assistant. "
            if req.is_call_start
            else ""
        )
        recording_active = bool(settings.call_recording_enabled and req.recording_consent)

        if req.is_call_start and not req.transcript.strip():
            return {
                "call_sid": req.call_sid,
                "provider": settings.telephony_provider,
                "ai_disclosure": True,
                "recording_active": recording_active,
                "reply": disclosure + "How can I help you with appointments or doctor availability today?",
                "transfer_to_human": False,
            }

        result = await agent_graph.ainvoke({
            "session_id": f"tel-{req.call_sid}",
            "hospital_id": req.hospital_id,
            "channel": "TELEPHONY",
            "language": req.language,
            "message": req.transcript or "Hello",
        })
        return {
            "call_sid": req.call_sid,
            "provider": settings.telephony_provider,
            "ai_disclosure": req.is_call_start,
            "recording_active": recording_active,
            "agent_used": result.get("agent_used"),
            "reply": disclosure + result.get("reply", ""),
            "transfer_to_human": bool(result.get("escalated_to_human", False)),
        }

    @router.post("/ai/voice/turn")
    async def handle_in_app_voice_turn(req: VoiceTurnRequest):
        result = await agent_graph.ainvoke({
            "session_id": req.session_id,
            "hospital_id": req.hospital_id,
            "patient_id": req.patient_id,
            "channel": "APP_VOICE",
            "language": req.language,
            "message": req.transcript,
        })
        return {
            "session_id": req.session_id,
            "language": req.language,
            "agent_used": result.get("agent_used"),
            "reply": result.get("reply", ""),
            "card_type": result.get("card_type", "none"),
            "escalated_to_human": bool(result.get("escalated_to_human", False)),
        }

    return router
