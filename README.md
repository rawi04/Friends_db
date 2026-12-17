# Friends App

A location-based social iOS application that connects users with nearby friend groups based on personality compatibility. Users take a personality test, get assigned a character type, and are matched with groups within a configurable radius — ensuring each group has one of every personality type.


<p align="center">
  <img src="docs/screenshots/welcome.png" alt="Welcome screen: The One Where You Find Your Friends" width="230" />
  <img src="docs/screenshots/login.png" alt="Log in screen: The One Where You Come Back" width="230" />
  <img src="docs/screenshots/register.png" alt="Sign up screen: The One Where You Join The Cast" width="230" />
</p>

Styled like a 90s sitcom: every screen is an episode ("The One Where You Join
The Cast"), on a purple apartment wall with a yellow peephole frame and an
orange couch. The look is drawn in SwiftUI code (`Theme.swift`), so it needs no
image assets.

Built as a full-stack group project at Fontys University of Applied Sciences (Semester 3, 2024).

---

## What It Does

- Users register, complete a **personality test**, and are assigned a character type
- The app searches for **nearby groups** (within a 10km radius) that still have an open slot for the user's character
- If no suitable group exists, the user can **create a new one** at their current location
- Groups have a **shared chat board** for members to communicate
- Users can **browse member profiles**, update their own profile, and upload a profile picture

---

## Tech Stack

| Layer | Technology |
|---|---|
| iOS Frontend | Swift, SwiftUI, MapKit |
| Backend | Node.js, TypeScript, LoopBack 4 |
| Database | PostgreSQL 15 |
| Auth | JWT + bcrypt |
| Containerization | Docker, Docker Compose |
| API Style | REST |

---

## Architecture

```
┌─────────────────────┐        REST API        ┌──────────────────────────┐
│   iOS App (Swift)   │ ─────────────────────► │  LoopBack 4 Server (TS)  │
│                     │                         │                          │
│  - SwiftUI Views    │                         │  Controllers             │
│  - MapKit           │ ◄───────────────────── │  Services                │
│  - JWT Auth         │      JSON responses     │  Repositories            │
└─────────────────────┘                         └────────────┬─────────────┘
                                                             │
                                                             ▼
                                                  ┌──────────────────────┐
                                                  │   PostgreSQL 15       │
                                                  │   (Docker container)  │
                                                  └──────────────────────┘
```

**Backend structure follows a layered pattern:**
- **Controllers** — handle HTTP requests and route logic
- **Services** — business logic (group matching, coordinate calculations, password hashing, JWT)
- **Repositories** — data access layer via LoopBack's repository pattern
- **DTOs** — typed request/response models separating API contracts from DB models

---

## Key Features & Logic

### Group Matching Algorithm
The `GroupSearchingService` handles the core matching logic:
1. Filters all groups to those within **10km** of the user's coordinates (using the Haversine formula)
2. From those, removes any group where the user's character type is already taken
3. From remaining candidates, selects the group with the **most members** (to fill groups before creating new ones)
4. If multiple groups tie on member count, picks the **closest** one

### Location-Based Search
- Uses device GPS via `LocationManager`
- Groups are pinned to coordinates on creation
- `MapViewController` renders nearby groups on an interactive map

### Authentication
- Registration validates email format, password strength, and minimum age
- Passwords hashed with **bcrypt**
- All protected endpoints require a **JWT Bearer token** obtained at login

---

## Project Structure

```
prj3-2024-ios-10-final_merge/
├── implementation/
│   ├── backend/
│   │   └── friends_server/
│   │       ├── src/
│   │       │   ├── controllers/     # REST endpoint handlers
│   │       │   ├── services/        # Business logic
│   │       │   ├── repositories/    # DB access layer
│   │       │   ├── models/          # LoopBack entity models
│   │       │   └── dtos/            # Request/response types
│   │       ├── initsql/             # DB init scripts
│   │       └── docker-compose.yml
│   └── frontend/
│       └── prj3_Friends_App/
│           ├── Controllers/         # UIKit controllers (MapView)
│           ├── Models/              # Data models & ViewModels
│           ├── Messages/            # Group chat views
│           ├── Views/               # SwiftUI screens
│           └── auth services/       # Auth & profile networking
└── analysis/
    └── documentation/               # Use cases, domain model, user stories
```

---

## Getting Started

### Prerequisites
- Docker & Docker Compose
- Node.js 18, 20, or 22
- Xcode 15+ (for iOS frontend)

### 1. Configure

Secrets live in a `.env` file that git ignores. Copy the template and fill it in:

```bash
cd prj3-2024-ios-10-final_merge/implementation/backend/friends_server
cp .env.example .env
```

| Variable | What it is |
|---|---|
| `JWT_SECRET` | **Required.** Long random string (`openssl rand -hex 32`) used to sign login tokens |
| `DATABASE_URL` | Hosted PostgreSQL URL (Render, Neon, ...). Leave empty to use Docker |
| `DATABASE_SSL` | `true` for hosted databases |
| `POSTGRES_USER`, `POSTGRES_PASSWORD`, `POSTGRES_DB` | Local Docker database |
| `PORT` | Server port, default `3000` |

Never commit `.env`; only `.env.example` belongs in git.

### 2. Start the Database

```bash
docker-compose up -d
```

This starts a PostgreSQL 15 container on port `5432` and runs the init SQL to create the `friends_db` database and `friends_user` role.

### 3. Run the Backend

```bash
npm install
npm start
```

The server starts on `http://localhost:3000`. Visit `http://localhost:3000/explorer` for the interactive API explorer.

### 4. Run the iOS App

Open `implementation/frontend/prj3_Friends_App/prj3_Friends_App.xcodeproj` in Xcode, update the base URL in `Constants.swift` to point to your backend, and run on a simulator or device.

---

## API Overview

| Method | Endpoint | Description |
|---|---|---|
| POST | `/register` | Create a new account |
| POST | `/login` | Authenticate and receive JWT |
| POST | `/profile` | Create user profile + character |
| GET | `/profile/{id}` | Fetch a user's profile |
| GET | `/groups/search` | Find compatible nearby groups |
| POST | `/groups` | Create a new group |
| POST | `/groups/{id}/join` | Join an existing group |
| GET | `/groups/{id}/messages` | Fetch group chat messages |
| POST | `/groups/{id}/messages` | Post a message to group chat |

Full endpoint documentation: [`endpoints_description.md`](implementation/backend/friends_server/endpoints_description.md)

---

## My Contributions

> *This was a group project (team of 5). My personal contributions:*

- Built the SwiftUI frontend screens: LoginPage, RegistrationView, HomePage, FirstPage, GroupBoardView, MessageView, and related views
- Integrated the existing REST backend with the iOS frontend - connecting authentication, profile, group, and messaging endpoints to their corresponding UI screens
- Implemented ProfileFetch for retrieving and displaying user profile data
---

## Team

Built by iOS-10 at Fontys University of Applied Sciences, Semester 3 (2024).

---

## Notes

- This project was developed for educational purposes as part of the Fontys IT curriculum
- The backend uses LoopBack 4, a TypeScript framework for building REST APIs with PostgreSQL
- Location permissions are required on iOS for the group discovery feature to work
- The app asks for notification permission after login, not on first launch

<details>
<summary>Before the redesign</summary>
<img src="docs/screenshots/before-first-page.png" alt="The old start screen" width="230" />
</details>
