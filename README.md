# SWARAH-AI
### Your Voice. Your Safety.

> An AI-powered, voice-first women's safety and emergency response ecosystem designed for low-friction emergency activation, automated escalation, real-time location sharing, and multi-device continuity.

[![Flutter](https://img.shields.io/badge/Flutter-Web-blue?logo=flutter)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3.x-blue?logo=dart)](https://dart.dev/)
[![FastAPI](https://img.shields.io/badge/FastAPI-Backend-009688?logo=fastapi)](https://fastapi.tiangolo.com/)
[![Twilio](https://img.shields.io/badge/Twilio-Voice%20%26%20SMS-F22F46?logo=twilio)](https://www.twilio.com/)
[![Riverpod](https://img.shields.io/badge/State%20Management-Riverpod-42A5F5)](https://riverpod.dev/)
[![WebSockets](https://img.shields.io/badge/Real--Time-WebSockets-black)](https://developer.mozilla.org/en-US/docs/Web/API/WebSockets_API)

---

## 🎥 Project Demo

A complete demonstration of the current SWARAH-AI application:

**[▶ Watch SWARAH-AI Demo](./SWARAH%20DEMO.mp4)**

---

## 📌 Overview

SWARAH-AI is an autonomous, AI-powered personal safety ecosystem designed around a simple principle:

> **Emergency assistance should require as little interaction as possible.**

Traditional emergency applications often depend on the user unlocking a smartphone, opening an application, navigating to an SOS button, and manually contacting someone.

SWARAH-AI explores a different approach.

The system combines:

- Voice-first emergency activation
- Voice verification and speaker authentication architecture
- Multi-level emergency escalation
- Automated SMS and voice-call workflows
- Real-time location and telemetry
- Emergency contact monitoring
- Smartphone and smartwatch continuity
- AI-assisted emergency response
- Safety timers and simulated emergency scenarios
- A future dedicated wearable hardware layer

The current repository contains the **Flutter Web implementation and supporting backend architecture**. Some mobile-native and hardware capabilities are represented through web-safe fallbacks, simulations, or prototype architectures.

---

# 🎯 Core Objectives

SWARAH-AI is designed around five primary objectives:

### 1. Zero-Friction Activation

Reduce dependency on screen interaction during an emergency through voice-based activation workflows.

### 2. Intelligent Emergency Escalation

Move beyond a single SOS action by using different activation levels to determine the appropriate emergency response.

### 3. Real-Time Communication

Provide trusted contacts with live location and emergency telemetry where supported.

### 4. Multi-Device Continuity

Explore a system in which the smartphone is not the only safety endpoint.

### 5. Fail-Safe Architecture

When a browser, phone, network, or device cannot perform a specific operation, the system should fall back to an alternative workflow instead of silently failing.

---

# 🚨 Emergency Response Architecture

SWARAH-AI uses a tiered emergency escalation model.

```text
                 USER
                   │
                   ▼
            Voice Activation
                   │
                   ▼
          Voice Verification
                   │
                   ▼
        ┌─────────────────────┐
        │ Emergency Escalator │
        └──────────┬──────────┘
                   │
       ┌───────────┼───────────┐
       ▼           ▼           ▼
    LEVEL 1     LEVEL 2      LEVEL 3
       │           │           │
       ▼           ▼           ▼
  Trusted       Police      Police +
  Contacts      Dispatch    Medical
       │           │        Emergency
       ▼           ▼           ▼
   GPS Link    GPS + Call   GPS + Calls
