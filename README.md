# MindHaven

A full-stack mental health support platform for university students, connecting them with peer counsellors through appointment booking, real-time chat, journaling, mood tracking, and an AI support companion.

<!-- TODO: add the live demo link back once the backend database is hosted again:
**Live demo:** https://mind-haven-lemon.vercel.app
-->

<!-- TODO: add 2–3 screenshots in a docs/ folder, for example:
![Student dashboard](docs/student-dashboard.png)
![Counsellor chat](docs/counsellor-chat.png)
![Admin analytics](docs/admin-analytics.png)
-->

---

## About

MindHaven was built for the Software Engineering Project I course at USIU-Africa to explore how technology can make peer counselling more accessible to university students. Students can reach support when it suits them, counsellors can manage their sessions in one place, and administrators can see wellbeing trends and follow up on students who may be at risk.

## Features

**Students**
- Book appointments with peer counsellors based on their availability
- Chat with a counsellor in real time during a session (Socket.IO)
- Keep a private journal (create, edit, delete entries)
- Log a daily mood score and view mood trends on charts (Chart.js)
- Browse mental health resources
- View past session history
- Talk to **Haven**, an AI support companion (Anthropic Claude API) with safety guidelines, including directing students in crisis to the Befrienders Kenya helpline

**Counsellors**
- Dashboard of appointments and sessions
- Set and update availability
- Real-time chat with students
- Counsellor accounts require admin approval before first login

**Administrators**
- Manage users (activate, suspend, verify counsellors)
- Review **risk flags**: journal entries containing high-risk keywords are automatically flagged for follow-up
- Analytics dashboard (e.g. unreviewed flags, risk trends by month)
- Manage the resource library

## Tech Stack

| Layer | Technologies |
|---|---|
| Frontend | React 18, React Router, Vite, Chart.js, Socket.IO client |
| Backend | Node.js 18, Express, Socket.IO |
| Database | MySQL (mysql2 connection pool), 14 tables |
| Auth & Security | JWT, bcrypt password hashing, role-based access control |
| AI | Anthropic Claude API |
| Deployment | Vercel (frontend), Render (API), Railway (MySQL) |

## Architecture

```
React (Vite) client ──REST (JWT)──▶ Express API ──▶ MySQL
        │                               │
        └──── Socket.IO (JWT auth) ─────┘
                                        └──▶ Anthropic API (AI companion)
```

- The **REST API** is split into route modules: `auth`, `users`, `appointments`, `sessions`, `messages`, `journal`, `mood`, `resources`, `admin`, `ai-chat`.
- **Three roles** (student, counsellor, admin) are enforced in two places: protected routes on the frontend and `roleCheck` middleware on the backend.
- **Socket.IO connections are authenticated** with the same JWT as the REST API, and each counselling session has its own chat room.
- The **AI companion's instructions and API key stay on the server**. The browser only ever talks to the MindHaven API.

## Security

- Passwords are hashed with bcrypt (cost factor 12).
- All database queries are parameterised to prevent SQL injection.
- JWT-based authentication for both REST endpoints and WebSocket connections.
- Role-based authorisation middleware on protected endpoints.
- Generic error messages on login to avoid revealing whether an account exists.
- Suspended accounts and unverified counsellors are blocked at login.
- Secrets (database credentials, JWT secret, API keys) are loaded from environment variables and are never committed.

## Getting Started

### Prerequisites
- Node.js 18+
- MySQL 8+
- An Anthropic API key (only needed for the AI companion)

### 1. Clone the repository
```bash
git clone https://github.com/stellandegwa853/MindHaven.git
cd MindHaven
```

### 2. Set up the database
Open [`server/database/schema.sql`](server/database/schema.sql) and replace `REPLACE_WITH_BCRYPT_HASH` with a bcrypt hash of the admin password you want (the file explains how to generate one). Then run:
```bash
mysql -u root -p < server/database/schema.sql
```
This creates the `mental_health_db` database, all tables and indexes, a default admin account and some sample resources.

### 3. Configure environment variables
```bash
cp server/.env.example server/.env   # backend: database, JWT secret, Anthropic key
cp .env.example .env                 # frontend: URL of the API
```

### 4. Run the backend
```bash
cd server
npm install
npm start          # runs on http://localhost:5000
```

### 5. Run the frontend
In a new terminal, from the project root:
```bash
npm install
npm run dev        # runs on http://localhost:5173
```

## API Overview

| Base route | Purpose |
|---|---|
| `/api/auth` | Register, login, current user |
| `/api/users` | Profile, counsellor list, availability |
| `/api/appointments` | Book and update appointments |
| `/api/sessions` | Counselling sessions |
| `/api/messages` | Session chat history |
| `/api/journal` | Journal CRUD with risk detection |
| `/api/mood` | Mood logging and history |
| `/api/resources` | Resource library |
| `/api/admin` | User management, risk flags, analytics |
| `/api/ai-chat` | AI support companion |
| `/api/health` | Health check |

## Roadmap

- [ ] Add automated tests for the API (Jest + Supertest)
- [ ] Split large page components into smaller reusable components
- [ ] Restrict CORS to the deployed frontend's domain

## Disclaimer

MindHaven is a student project and is not a substitute for professional mental health care. If you are in crisis in Kenya, contact Befrienders Kenya on **0800 723 253**.

## Author

**Stella Ndegwa**, Software Engineering student at USIU-Africa
[GitHub](https://github.com/stellandegwa853) · [LinkedIn](https://www.linkedin.com/in/YOUR-HANDLE) <!-- TODO: add your LinkedIn URL -->
