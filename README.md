# GoRide - Ride-Sharing and Transportation Management System

Software Engineering course project, Palestine Polytechnic University.

## Team
| Name |
|---|
| Alaa alnatsha |
| Alaa qufaisha |
| Mohammed Ebido |

## Overview
A web and mobile ride-sharing platform connecting passengers with nearby approved drivers.
Architecture: Client-Server, layered (controllers -> services -> repositories -> database).
Patterns: Strategy (pricing), Observer (notifications), Adapter (map and payment services), Repository.

## Repository structure
- `docs/` - SRS and diagrams
- `frontend/` - web client
- `backend/` - REST API (controllers, services, repositories, models, adapters, middleware, tests)
- `database/` - `schema.sql`, `seed.sql`
- `.github/workflows/` - CI

## Workflow
- Branches: `main` (stable), `develop` (integration), `feature/PROJ-xx-name` (one per Jira ticket)
- Commit messages start with the Jira ticket ID, e.g. `PROJ-12 add ride request service`
- Pull requests need one review before merging

## Links
- Jira board: <insert URL>
- SRS: see `docs/`
