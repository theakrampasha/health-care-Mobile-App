from datetime import date
from typing import Any, Optional
import httpx
from .config import settings


class BackendClient:
    """Strictly scoped HTTP client for Spring Boot backend APIs (never raw SQL)."""

    def __init__(self, base_url: Optional[str] = None) -> None:
        self.base_url = (base_url or settings.spring_boot_base_url).rstrip("/")

    async def get_doctors(self, hospital_id: int) -> list[dict[str, Any]]:
        async with httpx.AsyncClient(timeout=6.0) as client:
            resp = await client.get(
                f"{self.base_url}/doctors",
                params={"hospitalId": hospital_id},
            )
            resp.raise_for_status()
            return resp.json()

    async def get_available_slots(
        self, hospital_id: int, doctor_id: int, target_date: Optional[str] = None
    ) -> list[dict[str, Any]]:
        d = target_date or date.today().isoformat()
        async with httpx.AsyncClient(timeout=6.0) as client:
            resp = await client.get(
                f"{self.base_url}/doctors/{doctor_id}/slots",
                params={"hospitalId": hospital_id, "date": d},
            )
            resp.raise_for_status()
            return resp.json()

    async def book_appointment(
        self,
        auth_token: str,
        patient_id: int,
        doctor_id: int,
        slot_id: int,
        channel: str,
        idempotency_key: str,
    ) -> dict[str, Any]:
        async with httpx.AsyncClient(timeout=8.0) as client:
            resp = await client.post(
                f"{self.base_url}/appointments",
                headers={"Authorization": f"Bearer {auth_token}"},
                json={
                    "patientId": patient_id,
                    "doctorId": doctor_id,
                    "slotId": slot_id,
                    "bookingChannel": channel,
                    "idempotencyKey": idempotency_key,
                },
            )
            resp.raise_for_status()
            return resp.json()
