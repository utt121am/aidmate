# AidMate Flutter API Contract (Proposed)

This document describes the **proposed** client-side contract for the future Spring Boot backend.
These endpoints are **not implemented** by the mobile app against a real server in this prototype.
The Flutter app runs in local mock mode (`USE_MOCK_API=true`, `APP_ENV=development`).

## Base URL
- Android emulator (dev): `http://10.0.2.2:8080/api/v1`
- Physical device (dev): use a reachable LAN/hosted HTTPS URL (not `localhost`)
- Production: HTTPS only

## Auth
### POST `/api/v1/auth/login`
Request:
```json
{ "identifier": "email-or-phone", "password": "string" }
```
Response:
```json
{ "accessToken": "jwt", "refreshToken": "jwt", "user": { "id": "string", "name": "string", "identifier": "string" } }
```

### POST `/api/v1/auth/register`
Request:
```json
{ "name": "string", "identifier": "email-or-phone", "password": "string" }
```
Response: same shape as login.

### POST `/api/v1/auth/refresh`
Request: `{ "refreshToken": "jwt" }`
Response: `{ "accessToken": "jwt", "refreshToken": "jwt" }`

### GET `/api/v1/users/me`
Auth: `Authorization: Bearer <accessToken>`
Response: `{ "id": "string", "name": "string", "identifier": "string" }`

## First Aid
### GET `/api/v1/first-aid`
Response:
```json
{ "items": [ { "id": "string", "title": "string", "category": "string", "summary": "string", "steps": ["string"], "warning": "string", "reviewedBy": "string", "reviewedAt": "ISO-8601", "sourceName": "string" } ] }
```

### GET `/api/v1/first-aid/{id}`
Response: single first-aid item.

## AI Assistant (future, medically reviewed workflow required)
### POST `/api/v1/ai/conversations`
Response: `{ "conversationId": "string" }`

### POST `/api/v1/ai/conversations/{id}/messages`
Request: `{ "message": "string" }`
Response: `{ "message": { "id": "string", "role": "assistant", "text": "string", "createdAt": "ISO-8601", "disclaimer": "string" } }`

## Hospitals
### GET `/api/v1/hospitals?lat=&lng=&q=`
Response:
```json
{ "items": [ { "id": "string", "name": "string", "address": "string", "phone": "string", "distanceMeters": 0, "facilities": ["string"], "openStatus": "string", "isOpenNow": true } ] }
```

## Client rules
- No tokens/passwords in logs.
- Access/refresh tokens stored only in secure storage.
- No automatic retry for non-idempotent emergency actions.
- Client validates input for UX; server must validate for security.
- UI must not claim emergency actions succeeded without backend confirmation.
