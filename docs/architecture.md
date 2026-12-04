# Architecture

## Phase 1

The Flutter client is the cross-platform product interface. It uses Material 3, Riverpod state management, a custom-painted scene canvas, and platform-backed preferences for local session persistence. The screen adapts at a wide-layout breakpoint: desktop receives a session sidebar, central canvas, and conversation/research panel; compact layouts receive bottom navigation and dedicated Learn, Sessions, and Research views.

The backend runs independently as a FastAPI service. Its versioned health endpoint is the only API feature in Phase 1. The client uses a debug-only loopback default (Android emulator: `10.0.2.2`; desktop: `127.0.0.1`). Release builds require `VOXVISION_API_URL`, so a mobile release cannot accidentally target the device's own localhost.

Demo prompt handling runs locally and only selects predefined diagram templates or applies a deterministic highlight to the current scene. It is not an LLM and does not retrieve real sources.

## Planned boundaries

- `app/lib/models`: client-side scene, message, and session data.
- `app/lib/state`: Riverpod state and demo interaction behavior.
- `app/lib/services`: local persistence and backend transport.
- `app/lib/ui`: adaptive presentation and diagram rendering.
- `backend/app`: HTTP API, to be extended with validated schemas and isolated provider/retrieval services.

Provider keys belong only in backend environment configuration. Later cloud storage and sync must enforce authenticated per-user access; they are not part of the Phase 1 local demo.
