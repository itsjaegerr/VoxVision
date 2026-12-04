# API

The Phase 1 backend is an independent FastAPI service.

## Health

`GET /api/v1/health`

Example response:

```json
{
  "status": "ok",
  "service": "voxvision-api",
  "mode": "demo"
}
```

The endpoint does not return environment variables, provider credentials, or user data. Interactive API documentation is available at `/docs` while the development server is running.

Conversation generation, streaming, PDF upload/search, external research, authentication, and session synchronization are not available in Phase 1.
