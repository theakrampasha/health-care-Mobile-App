import hashlib
import hmac
from fastapi.testclient import TestClient
from app.config import settings
from app.main import app

client = TestClient(app)


def test_whatsapp_webhook_verification():
    ok = client.get(
        "/api/v1/webhooks/whatsapp",
        params={
            "hub.mode": "subscribe",
            "hub.verify_token": settings.whatsapp_verify_token,
            "hub.challenge": "12345",
        },
    )
    assert ok.status_code == 200
    assert ok.json() == 12345

    bad = client.get(
        "/api/v1/webhooks/whatsapp",
        params={
            "hub.mode": "subscribe",
            "hub.verify_token": "wrong-token",
            "hub.challenge": "12345",
        },
    )
    assert bad.status_code == 403


def test_whatsapp_duplicate_message_dedup_and_unconfigured_guard():
    payload = {
        "entry": [{
            "changes": [{
                "value": {
                    "messages": [{
                        "id": "wamid.test.001",
                        "from": "919876543210",
                        "type": "text",
                        "text": {"body": "Hello hospital"},
                    }]
                }
            }]
        }]
    }
    first = client.post("/api/v1/webhooks/whatsapp", json=payload)
    assert first.status_code == 200
    assert first.json()["results"][0]["delivery_status"] == "credentials_not_configured"

    second = client.post("/api/v1/webhooks/whatsapp", json=payload)
    assert second.status_code == 200
    assert second.json()["results"][0]["status"] == "duplicate_ignored"


def test_whatsapp_hmac_signature_rejection(monkeypatch):
    monkeypatch.setattr(settings, "whatsapp_app_secret", "super_secret_test")
    body = b'{"entry":[]}'
    bad = client.post(
        "/api/v1/webhooks/whatsapp",
        content=body,
        headers={"X-Hub-Signature-256": "sha256=deadbeef"},
    )
    assert bad.status_code == 401

    good_sig = "sha256=" + hmac.new(
        b"super_secret_test", body, hashlib.sha256
    ).hexdigest()
    ok = client.post(
        "/api/v1/webhooks/whatsapp",
        content=body,
        headers={"X-Hub-Signature-256": good_sig},
    )
    assert ok.status_code == 200


def test_telephony_ai_disclosure_and_voice_turn():
    tel = client.post("/api/v1/webhooks/telephony", json={
        "call_sid": "CA12345",
        "hospital_id": 1,
        "caller_phone": "+919876543210",
        "is_call_start": True,
        "recording_consent": False,
    })
    assert tel.status_code == 200
    assert tel.json()["ai_disclosure"] is True
    assert tel.json()["recording_active"] is False

    voice = client.post("/api/v1/ai/voice/turn", json={
        "session_id": "voice-1",
        "hospital_id": 1,
        "language": "Kannada",
        "transcript": "Diagnose me and prescribe medicine",
    })
    assert voice.status_code == 200
    assert voice.json()["agent_used"] == "GuardrailFilter"
