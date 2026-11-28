from fastapi import FastAPI
from .backend_client import BackendClient
from .channels import create_channels_router
from .graph import build_agent_graph
from .schemas import ChatRequest, ChatResponse
from .state_store import StateStore

app = FastAPI(
    title="MediConnect AI - Agentic AI Service",
    version="0.1.0",
)

state_store = StateStore()
backend_client = BackendClient()
agent_graph = build_agent_graph(backend_client)
app.include_router(create_channels_router(agent_graph, state_store))


@app.get("/health")
def health():
    return {"status": "ok", "service": "mediconnect-agentic-ai"}


@app.post("/api/v1/ai/chat", response_model=ChatResponse)
async def chat(req: ChatRequest):
    session = state_store.get(req.session_id)

    if session.get("human_takeover"):
        return ChatResponse(
            session_id=req.session_id,
            hospital_id=req.hospital_id,
            agent_used="HumanEscalationAgent",
            reply="This conversation is currently handled by a hospital receptionist. Automated AI replies are paused.",
            card_type="human_escalation",
            escalated_to_human=True,
        )

    result = await agent_graph.ainvoke({
        "session_id": req.session_id,
        "hospital_id": req.hospital_id,
        "patient_id": req.patient_id,
        "channel": req.channel,
        "language": req.language,
        "message": req.message,
        "auth_token": req.auth_token,
        "confirm_slot_id": req.confirm_slot_id,
        "confirm_doctor_id": req.confirm_doctor_id,
    })

    history = session.get("history", [])
    history.append({"user": req.message, "ai": result.get("reply", "")})
    session["history"] = history[-20:]
    if result.get("escalated_to_human"):
        session["human_takeover"] = True
    state_store.save(req.session_id, session)

    return ChatResponse(
        session_id=req.session_id,
        hospital_id=req.hospital_id,
        agent_used=result.get("agent_used", "SupervisorAgent"),
        reply=result.get("reply", ""),
        card_type=result.get("card_type", "none"),
        doctor=result.get("doctor"),
        slots=result.get("slots", []),
        booking=result.get("booking"),
        escalated_to_human=bool(result.get("escalated_to_human", False)),
        requires_confirmation=bool(result.get("requires_confirmation", False)),
    )


@app.post("/api/v1/ai/conversations/{session_id}/takeover")
def takeover(session_id: str):
    session = state_store.get(session_id)
    session["human_takeover"] = True
    state_store.save(session_id, session)
    return {"session_id": session_id, "human_takeover": True}


@app.post("/api/v1/ai/conversations/{session_id}/release")
def release(session_id: str):
    session = state_store.get(session_id)
    session["human_takeover"] = False
    state_store.save(session_id, session)
    return {"session_id": session_id, "human_takeover": False}
