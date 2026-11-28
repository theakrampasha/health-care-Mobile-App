# MediConnect AI — Project Structure

This repository is organized into clearly separated **Frontend**, **Backend**, **Agentic AI**, and **Database** folders:

| Folder | Role | Tech Stack | Status |
|---|---|---|---|
| `mediconnect_ai/` | **Frontend (Android App)** | Flutter, Dart, Kotlin, Material 3 | **Ready (Phase 2 Demo Mode)** |
| `backend/` | **Hospital Backend** | Java 17, Spring Boot, MySQL, Flyway | **Scheduled (Phase 3)** |
| `agentic_ai_service/` | **Agentic AI Backend** | Python, FastAPI, LangGraph, Redis, Qdrant | **Scheduled (Phase 5)** |
| `database/` | **Database Migrations** | MySQL 8.0 SQL / Flyway scripts | **Scheduled (Phase 3)** |
| `deployment/` | **DevOps & Docker** | Docker, Docker Compose, `.env.example` | **Scheduled (Phase 10)** |
| `documentation/` | **Architecture & Progress** | Markdown docs & phase tracking | **Active** |

> **Tip for Android Studio:** `.idea/`, `.dart_tool/`, and `build/` are IDE/Flutter-generated folders. Do not edit them manually; open `mediconnect_ai/` directly if you only want to view the Flutter frontend.
