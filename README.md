# 🏥 health-care-Mobile-App

### Agentic AI-Powered Healthcare and Hospital Appointment Booking Android Application

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart)](https://dart.dev)
[![Spring Boot](https://img.shields.io/badge/Spring_Boot-3.x-green?logo=springboot)](https://spring.io/projects/spring-boot)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.100+-teal?logo=fastapi)](https://fastapi.tiangolo.com)
[![MySQL](https://img.shields.io/badge/MySQL-8.0-orange?logo=mysql)](https://www.mysql.com)
[![Python](https://img.shields.io/badge/Python-3.10+-yellow?logo=python)](https://www.python.org)
[![LangGraph](https://img.shields.io/badge/LangGraph-Agentic_AI-purple)](https://github.com/langchain-ai/langgraph)

---

## 1. Project Overview

**health-care-Mobile-App** is an Agentic AI-powered healthcare Android application designed to simplify hospital appointment booking, improve doctor management, reduce manual administrative workload and enhance patient accessibility through intelligent healthcare automation.

The application combines Flutter mobile development, Spring Boot REST APIs, MySQL database management and FastAPI-based Agentic AI orchestration.

---

## 2. Problem Statement

Traditional hospital booking and queue management systems suffer from:
- Long physical wait times and lack of real-time queue/token visibility.
- Fragmented communication between patients, doctors, and hospital administrators.
- Complex booking flows that increase friction for patients seeking timely medical care.
- Lack of intelligent conversational assistance for symptom checking, doctor recommendation, and instant appointment booking.

---

## 3. Project Objectives

- **Streamlined Appointment Booking:** Provide patients with a lightning-fast, intuitive mobile interface to browse departments, view doctor availability, and book appointments instantly.
- **Real-Time Token Tracking:** Enable live consultation queue tracking and digital pass generation.
- **Robust Hospital Administration:** Empower administrators with centralized dashboard control for doctor onboarding, schedule management, fee configuration, and appointment oversight.
- **Agentic AI Orchestration:** Integrate intelligent conversational agents (via LangGraph and FastAPI) to assist patients with natural language queries, doctor matching, and booking confirmations.
- **Secure & Scalable Architecture:** Implement secure JWT authentication, role-based access control, and persistent data synchronization between client and backend.

---

## 4. Key Features

- **Unified Login & Role-Based Access:** Single entry point for both Patients and Hospital Administrators with automatic role-based dashboard routing.
- **Digital Pass & Token System:** Automated token generation (`C-14`, `T-02`, etc.) for every confirmed appointment.
- **Live Sync & Demo/Live Mode:** Seamless transition between local demo mode (with preloaded mock data) and live backend synchronization.
- **Interactive Doctor Management:** Add, edit, remove, and restore doctors with department categorization, consultation fees, and availability slots.
- **Smart Notifications:** Real-time reminders and status updates for upcoming appointments.

---

## 5. Hospital Administrator Dashboard

- **Centralized Control Panel:** Monitor total appointments, active doctors, and hospital metrics.
- **Doctor Lifecycle Management:** Onboard new doctors, update consultation fees, toggle availability status, and perform soft-delete/restoration.
- **Queue Oversight:** View real-time patient queues across departments.
- **Persistent Admin Authentication:** Secure development administrator access (`9998887776`).

---

## 6. Patient Dashboard

- **Department & Doctor Browser:** Explore specialized medical departments and view doctor profiles.
- **Instant Booking Engine:** Select date/time slots and generate digital appointment passes with QR codes.
- **Bookings & History:** View upcoming appointments, token numbers, and past visit summaries.
- **AI Health Assistant:** Access chat and voice-enabled AI assistants for healthcare guidance.

---

## 7. Unified Authentication and Registration

- **Mobile Number Authentication:** Secure sign-in using registered mobile number and password.
- **Patient Registration:** Streamlined sign-up collecting patient profile details, emergency contacts, and medical history notes.
- **Protected Routes:** Automatic session validation and route guards preventing unauthorized access to protected dashboard screens.

---

## 8. Doctor Management

- **Department Assignment:** Organize doctors by Cardiology, General Medicine, Pediatrics, Orthopedics, Neurology, etc.
- **Fee & Availability Control:** Set consultation fees and working hours.
- **Removal & Restoration:** Safely deactivate or restore doctor profiles without breaking appointment history integrity.

---

## 9. Appointment Booking Workflow

1. Patient selects department and browsing available doctors.
2. Selects preferred consultation date and available time slot.
3. Confirms booking details and consultation fee.
4. System generates unique token number and digital pass with QR verification.
5. Notification dispatched to patient dashboard and backend sync queue.

---

## 10. Agentic AI Architecture

Powered by **FastAPI** and **LangGraph**, the Agentic AI service orchestrates multi-step reasoning workflows for patient inquiries. It interacts securely with backend services to retrieve doctor schedules and execute bookings conversationally.

---

## 11. AI Agent Responsibilities

- **Symptom Assessment & Triage:** Guide patients to appropriate medical departments based on reported symptoms.
- **Doctor Recommendation:** Suggest available specialists matching patient criteria.
- **Conversational Booking:** Complete appointment reservations directly through chat or voice interface.
- **Guardrails & Safety:** Enforce strict medical disclaimer policies and prevent unauthorized prompt injection.

---

## 12. System Architecture Diagram

```mermaid
graph TD
    subgraph Mobile Client [Flutter Android App]
        UI[Material 3 UI / Compose]
        Auth[Auth Provider & Route Guards]
        Prov[State Providers / Riverpod]
    end

    subgraph Backend Services
        SB[Spring Boot REST API]
        AI[FastAPI & LangGraph Agentic AI]
    end

    subgraph Database Layer
        MySQL[(MySQL Relational Database)]
    end

    UI -->|HTTPS / REST| SB
    UI -->|AI Prompts / Voice| AI
    SB --> MySQL
    AI --> SB
```

---

## 13. Application Workflow

```mermaid
sequenceDiagram
    participant P as Patient
    participant App as Flutter Mobile App
    participant SB as Spring Boot Backend
    participant DB as MySQL Database

    P->>App: Enter Mobile & Password / Register
    App->>SB: Authenticate / Register Request
    SB->>DB: Query User / Hash Password
    DB-->>SB: Return User Entity & Roles
    SB-->>App: Return JWT Token & Role
    P->>App: Browse Doctors & Select Slot
    App->>SB: Create Appointment Request
    SB->>DB: Save Appointment & Generate Token
    DB-->>SB: Confirmation
    SB-->>App: Booking Pass & Token Number
    App-->>P: Display Digital Pass & QR
```

---

## 14. Technology stack

- **Mobile Frontend:** Flutter 3.x, Dart 3.x, Material 3, Provider / State Management
- **Backend Services:** Spring Boot 3.x (Java), FastAPI (Python 3.10+)
- **AI Orchestration:** LangGraph, Pydantic, Uvicorn
- **Database:** MySQL 8.0, Hibernate / JPA
- **Testing:** Flutter Test, JUnit, Pytest

---

## 15. Actual Project Folder Structure

```text
health-care-Mobile-App/
├── mediconnect_ai/             # Flutter Android application
│   ├── android/                # Android native configuration
│   ├── lib/                    # Dart source code (screens, models, providers)
│   ├── test/                   # Flutter automated tests (including Dr. Sync Test)
│   └── pubspec.yaml            # Flutter dependencies
├── backend/                    # Spring Boot backend
│   ├── src/main/java/          # Java controllers, entities, services, security
│   ├── src/main/resources/     # application.yml configuration
│   └── pom.xml                 # Maven configuration
├── agentic_ai_service/         # FastAPI & LangGraph AI service
│   ├── app/                    # Python API routes, agents, graph, guardrails
│   ├── tests/                  # Pytest test suite
│   └── requirements.txt        # Python dependencies
├── database/                   # Database schemas and migration scripts
├── deployment/                 # Deployment guides and scripts
└── documentation/              # Architecture and development notes
```

---

## 16. Installation Prerequisites

Ensure you have the following installed on your development machine:
- Flutter SDK (3.19 or higher)
- Java Development Kit (JDK 17+)
- Python (3.10 or higher)
- Maven (3.8+)
- MySQL Server (8.0+)
- Android Studio / Android SDK (API 34+)

---

## 17. Repository Cloning Instructions

```bash
git clone https://github.com/theakrampasha/health-care-Mobile-App.git
cd health-care-Mobile-App
```

---

## 18. Flutter Setup

```bash
cd mediconnect_ai
flutter pub get
flutter analyze
flutter test
```

---

## 19. Spring Boot Setup

```bash
cd backend
mvn clean install
mvn test
```

---

## 20. FastAPI Setup

```bash
cd agentic_ai_service
python -m venv .venv
source .venv/bin/activate  # On Windows: .venv\Scripts\activate
pip install -r requirements.txt
python -m pytest
```

---

## 21. MySQL Configuration

1. Create a MySQL database named `mediconnect_db` (or corresponding configured name).
2. Update `backend/src/main/resources/application.yml` with your local MySQL credentials:
   ```yaml
   spring:
     datasource:
       url: jdbc:mysql://localhost:3306/mediconnect_db?useSSL=false&serverTimezone=UTC
       username: root
       password: your_password
   ```

---

## 22. Android Device Testing

Connect an Android device or emulator with USB debugging enabled:
```bash
cd mediconnect_ai
flutter run
```

---

## 23. APK Generation

To build a debug APK:
```bash
cd mediconnect_ai
flutter build apk --debug
```

---

## 24. Automated Testing

Run tests across all modules:
- **Flutter:** `cd mediconnect_ai && flutter test`
- **Spring Boot:** `cd backend && mvn test`
- **FastAPI:** `cd agentic_ai_service && python -m pytest`

---

## 25. Security features

- BCrypt password hashing for user accounts and administrator credentials.
- Stateless JWT-based authentication filter for secure API endpoints.
- Role-based route guards in Flutter preventing unauthorized admin access.
- Input validation and guardrails in the Agentic AI service.

---

## 26. Current implementation status

- **Fully Implemented:** Unified login, patient registration, admin dashboard, doctor management (add/edit/remove/restore), appointment booking, token generation, Flutter UI, Spring Boot REST endpoints, and FastAPI Agentic AI service.
- **Local / Live Hybrid:** Supports local fallback mode for offline testing and live backend synchronization.

---

## 27. Known limitations

- Live backend sync requires active local MySQL server and Spring Boot server instances running concurrently.
- Voice AI features utilize simulated audio playback in local demo mode unless connected to live speech services.

---

## 28. Future enhancements

- Integration with WebSockets for real-time queue broadcasting.
- Push notification service via Firebase Cloud Messaging (FCM).
- Patient medical record encryption and DICOM viewer integration.

---

## 29. Developer information

- **Developer:** Akram Pasha
- **GitHub Profile:** [https://github.com/theakrampasha](https://github.com/theakrampasha)
- **Repository:** [https://github.com/theakrampasha/health-care-Mobile-App.git](https://github.com/theakrampasha/health-care-Mobile-App.git)
