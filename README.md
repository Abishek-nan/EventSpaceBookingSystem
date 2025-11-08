# Event Space Booking System

This repository contains a minimal, functional full-stack Event Space Booking system.

Structure
- backend/ — Node.js + Express + Sequelize (SQLite) API
- frontend/ — React frontend (Create React App style)

Quick start (local)
1. Backend
   - cd backend
   - cp .env.example .env
   - npm install
   - npm run seed
   - npm start
   - Server runs on: http://localhost:4000

2. Frontend
   - cd frontend
   - npm install
   - npm start
   - Frontend runs on: http://localhost:3000

Seeded admin (from seed script)
- email: admin@example.com
- password: adminpass

Notes
- Do NOT commit real secrets (.env with secrets) to a public repository.
- If you prefer Postgres, set DATABASE_URL in .env and install pg.
- This is a demo: consider adding validation, tests, and production-grade security for real deployments.
