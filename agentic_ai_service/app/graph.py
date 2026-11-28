from typing import Any, Optional, TypedDict
from langgraph.graph import END, StateGraph
from .backend_client import BackendClient
from .guardrails import check_guardrails


class AgentState(TypedDict, total=False):
    session_id: str
    hospital_id: int
    patient_id: Optional[int]
    channel: str
    language: str
    message: str
    auth_token: Optional[str]
    confirm_slot_id: Optional[int]
    confirm_doctor_id: Optional[int]
    intent: str
    agent_used: str
    reply: str
    card_type: str
    doctor: Optional[dict[str, Any]]
    slots: list[dict[str, Any]]
    booking: Optional[dict[str, Any]]
    escalated_to_human: bool
    requires_confirmation: bool


def build_agent_graph(backend_client: BackendClient):
    async def supervisor_node(state: AgentState) -> AgentState:
        msg = state["message"].lower()

        allowed, category, safe_msg = check_guardrails(state["message"])
        if not allowed:
            if category == "urgent_medical":
                return {
                    **state,
                    "intent": "escalation",
                    "agent_used": "HumanEscalationAgent",
                    "reply": safe_msg,
                    "card_type": "human_escalation",
                    "escalated_to_human": True,
                }
            return {
                **state,
                "intent": "blocked",
                "agent_used": "GuardrailFilter",
                "reply": safe_msg,
                "card_type": "none",
                "escalated_to_human": False,
            }

        if state.get("confirm_slot_id") and state.get("confirm_doctor_id"):
            return {**state, "intent": "confirm_booking"}

        if any(k in msg for k in ["human", "reception", "agent", "help desk", "complaint"]):
            return {**state, "intent": "escalation"}

        if any(k in msg for k in ["book", "appointment", "doctor", "slot", "cardio", "ortho", "pediatric", "dermat", "available"]):
            return {**state, "intent": "availability"}

        return {**state, "intent": "receptionist"}

    async def availability_node(state: AgentState) -> AgentState:
        hospital_id = state["hospital_id"]
        msg = state["message"].lower()
        try:
            doctors = await backend_client.get_doctors(hospital_id)
        except Exception:
            return {
                **state,
                "agent_used": "DoctorAvailabilityAgent",
                "reply": "I cannot reach the hospital scheduling service right now. Please try again in a moment or tap Human Receptionist.",
                "card_type": "none",
            }

        if not doctors:
            return {
                **state,
                "agent_used": "DoctorAvailabilityAgent",
                "reply": "No active doctors were found for this hospital.",
                "card_type": "none",
            }

        matched = next(
            (d for d in doctors if d.get("fullName", "").lower() in msg or d.get("bio", "").lower().split(".")[0] in msg),
            doctors[0],
        )
        try:
            slots = await backend_client.get_available_slots(hospital_id, int(matched["id"]))
        except Exception:
            slots = []

        if not slots:
            return {
                **state,
                "agent_used": "DoctorAvailabilityAgent",
                "reply": f"{matched['fullName']} currently has no open slots today. Would you like to join the waiting list or check another doctor?",
                "card_type": "none",
                "doctor": matched,
                "slots": [],
            }

        return {
            **state,
            "agent_used": "DoctorAvailabilityAgent",
            "reply": f"I found {matched['fullName']} ({matched['qualification']}) with verified slots below. Please select a slot to confirm your booking:",
            "card_type": "doctor_recommendation",
            "doctor": matched,
            "slots": slots[:6],
            "requires_confirmation": True,
        }

    async def appointment_node(state: AgentState) -> AgentState:
        token = state.get("auth_token")
        patient_id = state.get("patient_id")
        doctor_id = state.get("confirm_doctor_id")
        slot_id = state.get("confirm_slot_id")

        if not token or not patient_id:
            return {
                **state,
                "agent_used": "AppointmentAgent",
                "reply": "Please sign in with your patient account before confirming an appointment.",
                "card_type": "none",
            }

        try:
            booking = await backend_client.book_appointment(
                auth_token=token,
                patient_id=int(patient_id),
                doctor_id=int(doctor_id),
                slot_id=int(slot_id),
                channel=state.get("channel", "AI_CHAT"),
                idempotency_key=f"ai-{state['session_id']}-{slot_id}",
            )
            return {
                **state,
                "agent_used": "AppointmentAgent",
                "reply": f"Your appointment is confirmed! Booking code: {booking.get('bookingCode')}, Token: {booking.get('tokenNumber')}.",
                "card_type": "booking_confirmation",
                "booking": booking,
                "requires_confirmation": False,
            }
        except Exception as exc:
            return {
                **state,
                "agent_used": "AppointmentAgent",
                "reply": f"Could not complete booking: {exc}. That slot may have just been taken.",
                "card_type": "none",
            }

    async def escalation_node(state: AgentState) -> AgentState:
        return {
            **state,
            "agent_used": "HumanEscalationAgent",
            "reply": state.get("reply") or "I have created a support handoff ticket and paused AI responses. A hospital receptionist will assist you shortly.",
            "card_type": "human_escalation",
            "escalated_to_human": True,
        }

    async def receptionist_node(state: AgentState) -> AgentState:
        return {
            **state,
            "agent_used": "ReceptionistAgent",
            "reply": "I am MediConnect AI. I can search verified doctors, check live appointment slots, book/cancel appointments, or connect you to a human receptionist.",
            "card_type": "none",
        }

    def route_from_supervisor(state: AgentState) -> str:
        intent = state.get("intent", "receptionist")
        if intent == "blocked":
            return END
        if intent == "confirm_booking":
            return "appointment"
        if intent == "availability":
            return "availability"
        if intent == "escalation":
            return "escalation"
        return "receptionist"

    graph = StateGraph(AgentState)
    graph.add_node("supervisor", supervisor_node)
    graph.add_node("availability", availability_node)
    graph.add_node("appointment", appointment_node)
    graph.add_node("escalation", escalation_node)
    graph.add_node("receptionist", receptionist_node)

    graph.set_entry_point("supervisor")
    graph.add_conditional_edges("supervisor", route_from_supervisor)
    graph.add_edge("availability", END)
    graph.add_edge("appointment", END)
    graph.add_edge("escalation", END)
    graph.add_edge("receptionist", END)

    return graph.compile()
