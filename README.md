# Alumni Connect Portal

A web portal where alumni, students and faculty keep a shared directory, post updates, attend events, message each other and file reports, with admin approval of new accounts.

[![docker](https://github.com/saranshnaik/sem4-se-project/actions/workflows/docker.yml/badge.svg)](https://github.com/saranshnaik/sem4-se-project/actions/workflows/docker.yml)
![JavaScript](https://img.shields.io/badge/language-JavaScript-F7DF1E)
![Next.js](https://img.shields.io/badge/Next.js-14-black)
![Docker](https://img.shields.io/badge/docker-compose-2496ED)

## Demo

Screenshot: N/A (not captured yet). A real response from the running stack after registering an account (new accounts wait for admin approval):

```text
POST /api/auth/register  ->  {"message":"User registered successfully", ...}
POST /api/auth/login     ->  {"message":"Your account is not yet approved by the admin."}
```

## Problem

Alumni networks tend to live in scattered mailing lists and spreadsheets. This project, built for the course CS204 (Software Engineering), centralises alumni information, events, posts and messages in one portal, and documents the engineering process (requirements, use cases, data-flow diagrams) in `Documentation/`.

## Features

- Registration and login (bcrypt, JWT in a cookie) with roles: alumni, faculty, student, admin; accounts need admin approval
- Profiles (including image upload) and password change
- Events: list, create (admin/faculty), register
- Posts, direct messages, user search
- Reports (admin/faculty) and an admin page
- Role-protected routes through Next.js middleware

## Architecture

```mermaid
flowchart LR
    B[Browser] --> MW["middleware.js<br/>JWT check + role rules"]
    MW --> P["Next.js pages<br/>events, messages, profile, admin, reports"]
    P --> A["API routes /api/*<br/>auth, profile, events, posts, messages, reports, search, users"]
    A --> D["lib/db.js<br/>mysql2 pool"]
    D --> M[("MySQL 8.4<br/>users, events, eventregistrations, posts,<br/>messages, notifications, reports")]
```

Every request first passes the middleware, which verifies the token (`jose`) and applies role rules. Pages call API routes, which run SQL through one shared `mysql2` pool. The schema (7 tables) and sample rows are in `alumni_database.sql`.

## Tech stack

| Part | Choice |
|---|---|
| Web | Next.js 14.0.0 (pages router), React 18, Tailwind CSS 3 |
| API | Next.js API routes, `jsonwebtoken`, `jose`, `bcrypt`, `formidable` (uploads) |
| Database | MySQL 8 (Docker uses 8.4), `mysql2` |
| Runtime | Node 22 (`node:22-slim`), non-root user (uid 10001) |
| Docker | multi-stage image (about 1.1 GB) + `compose.yaml` with `web` and `db` |
| CI | GitHub Actions: build, start web + MySQL, smoke test on push, pull request and monthly |

## Quickstart (Docker)

```bash
git clone https://github.com/saranshnaik/sem4-se-project.git && cd sem4-se-project
docker build -t alumni-web:local .
docker compose up
```

Open http://localhost:3000. The first start loads `alumni_database.sql` into MySQL (data lives in the `dbdata` volume; `docker compose down -v` resets it). Defaults are for local use only; override with `ALUMNI_DB_PASSWORD`, `ALUMNI_DB_ROOT_PASSWORD`, `ALUMNI_JWT_SECRET` and `ALUMNI_PORT` (see `.env.example`).

New accounts must be approved before they can log in. To approve one you registered:

```bash
docker compose exec db sh -c 'mysql -ualumni -p"$MYSQL_PASSWORD" alumni_connect_portal -e "UPDATE users SET isApproved=1 WHERE email=\"you@example.com\""'
```

Smoke test (builds, starts both services, checks `/login`, register, the approval check and the non-root user):

```bash
sh scripts/smoke-test.sh
```

## Local development (without Docker)

Needs Node 18.17+ (Docker uses 22) and MySQL 8.

```bash
cp .env.example .env        # then edit the database values and JWT_SECRET
mysql -u root -p < alumni_database.sql
npm install
npm run dev
```

If MySQL runs on Linux, start it with `lower_case_table_names=1`: the code queries `Users` while the schema creates `users`, which only matches on case-insensitive systems (Windows, macOS default) or with that setting. A local database without TLS also needs `DB_SSL=false`; by default the app connects with TLS and certificate verification.

## Project structure

```text
src/pages/            pages and api/ routes (auth, profile, events, posts, messages, reports, search, users)
src/middleware.js     JWT check and role rules
src/lib/db.js         MySQL pool
src/context, hooks, services, components   client state and UI
alumni_database.sql   schema + sample data
Documentation/        SRS, use cases, DFD, viewpoints, softgoal graph
*.html                early static prototypes, kept for history
Dockerfile, compose.yaml, scripts/smoke-test.sh, .github/workflows/docker.yml
```

## Results / metrics

N/A: no evaluation.

## Limitations & roadmap

- A `.env` file is tracked in this repository. Its Azure values look like placeholders and the database values are local defaults, but it also holds a `JWT_SECRET`; change it if it was ever real. The Docker build never copies it.
- Table names are written as `Users` in queries and `users` in the schema (see above); compose works around it with a MySQL setting rather than a code change.
- Sample users in the SQL file have hashed passwords I don't know, so register a new account (and approve it as shown above).
- `socket.io` and `ws` are dependencies, but the repository contains no running WebSocket server (`websocket-server.js` is git-ignored), so messaging is request-based.
- The image is large (about 1.1 GB) because of the dependency tree.
- Roadmap: unify table-name casing, tests for the API, untrack `.env`, remove the old static HTML prototypes, add a screenshot.

## References

- Course CS204, Software Engineering (see `Documentation/`).
- Next.js, MySQL, Tailwind CSS documentation.
- Author: Saransh.

## License

No license granted; all rights reserved.
