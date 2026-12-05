# TfL Commuter & Campus Room Tracker

A FastAPI + PostgreSQL service that polls the TfL Unified API for live line
status and arrivals, and lets users check in and out of campus rooms.

**Status:** in progress. 

## Planned features
- Live line status, updated by a background worker
- Change-only history for disruption analytics
- Saved stops with live arrivals
- Room check-in/checkout with no double-booking, enforced by the database
- Auth, tests, CI and a public deployment

## Run the database locally
```bash
cp .env.example .env (Your TFL Key)
docker compose up -d
```