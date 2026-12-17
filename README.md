<div align="center">

# Friends

**Find your people nearby.** A location-based iOS app that matches you with a
small group of people around you, based on personality.

Swift · SwiftUI · MapKit · LoopBack 4 · PostgreSQL · Docker

<img src="docs/screenshots/welcome.png" alt="Welcome screen" width="250" />&nbsp;
<img src="docs/screenshots/register.png" alt="Create account screen" width="250" />&nbsp;
<img src="docs/screenshots/welcome-dark.png" alt="Welcome screen in dark mode" width="250" />

</div>

## How it works

1. **Take the personality test.** A short quiz assigns you one of six character types.
2. **Get matched.** The app looks for groups within 10 km that still need your type.
   Every group has one person of each type.
3. **Meet up.** Chat with your group on its board, browse members' profiles and
   plan to meet. No match nearby? Start a new group at your location.

Built as a full-stack group project at Fontys University of Applied Sciences
(Semester 3, 2024).

## Highlights

- **Group matching.** `GroupSearchingService` keeps groups within 10 km
  (Haversine formula), drops groups where your type is taken, prefers the
  fullest group to fill groups first, and breaks ties by distance.
- **Map.** MapKit shows nearby groups around your GPS location.
- **Auth.** Passwords hashed with bcrypt; protected endpoints need a JWT bearer
  token.
- **Design.** Editorial look: serif headlines, warm paper, sharp corners, light
  and dark mode. Every screen is titled like a sitcom episode ("The one where you
  join."). The design is plain SwiftUI code in `Theme.swift`, with no image assets.

## Quick start

You need Docker, Node.js 18, 20 or 22, and Xcode.

```bash
git clone https://github.com/rawi04/Friends_db.git
cd Friends_db/prj3-2024-ios-10-final_merge/implementation/backend/friends_server

cp .env.example .env          # then set JWT_SECRET (see below)
docker-compose up -d          # PostgreSQL 15 on port 5432
npm install
npm run migrate               # create the tables
npm start                     # http://localhost:3000, API explorer at /explorer
```

Then open
`prj3-2024-ios-10-final_merge/implementation/frontend/prj3_Friends_App/prj3_Friends_App.xcodeproj`,
set `Constants.server` to `http://localhost:3000`, and run on an iPhone simulator.

### Configuration

Secrets live in `friends_server/.env`, which git ignores. Only `.env.example`
is committed.

| Variable | Default | What it is |
|---|---|---|
| `JWT_SECRET` | none | **Required.** Long random string (`openssl rand -hex 32`) that signs login tokens |
| `DATABASE_URL` | empty | Hosted PostgreSQL URL (Render, Neon, …). Empty uses the local Docker database |
| `DATABASE_SSL` | `false` | `true` for hosted databases |
| `DB_USER`, `DB_PASSWORD`, `DB_NAME` | `friends_user`, `friends_password`, `friends_db` | Local database, created by `initsql/init.sql` |
| `POSTGRES_USER`, `POSTGRES_PASSWORD` | `postgres`, none | Superuser of the Docker container |
| `PORT` | `3000` | Server port |

## Architecture

```
┌──────────────────────┐   REST + JWT    ┌───────────────────────────┐
│  iOS app (SwiftUI)   │ ──────────────► │  LoopBack 4 server (TS)   │
│  views, MapKit,      │ ◄────────────── │  controllers → services   │
│  auth services       │      JSON       │  → repositories           │
└──────────────────────┘                 └─────────────┬─────────────┘
                                                       ▼
                                             ┌───────────────────┐
                                             │  PostgreSQL 15    │
                                             └───────────────────┘
```

- **Controllers** handle HTTP requests.
- **Services** hold the business logic: matching, coordinates, hashing, JWT.
- **Repositories** access the database through LoopBack's repository pattern.
- **DTOs** keep API contracts separate from database models.

<details>
<summary>Project structure</summary>

```
prj3-2024-ios-10-final_merge/
├── analysis/documentation/      use cases, domain model, user stories
└── implementation/
    ├── backend/friends_server/
    │   ├── src/controllers/     REST endpoints
    │   ├── src/services/        business logic
    │   ├── src/repositories/    data access
    │   ├── src/models/          database entities
    │   ├── src/dtos/            request and response types
    │   ├── initsql/             database setup scripts
    │   ├── docker-compose.yml
    │   └── .env.example
    └── frontend/prj3_Friends_App/prj3_Friends_App/
        ├── Theme.swift          colours, type, buttons, fields
        ├── Views/               welcome screen
        ├── Models/              data models and view models
        ├── Controllers/         map (UIKit)
        ├── Messages/            group board
        └── auth services/       auth and profile networking
```

</details>

## API

| Method | Endpoint | What it does |
|---|---|---|
| POST | `/register` | Create an account |
| POST | `/login` | Log in and receive a JWT |
| POST | `/profile` | Create a profile and character type |
| GET | `/profile/{id}` | Get a profile |
| GET | `/groups/search` | Find a matching group nearby |
| POST | `/groups` | Create a group |
| POST | `/groups/{id}/join` | Join a group |
| GET | `/groups/{id}/messages` | Read the group board |
| POST | `/groups/{id}/messages` | Post to the group board |

Full details: [`endpoints_description.md`](prj3-2024-ios-10-final_merge/implementation/backend/friends_server/endpoints_description.md)

## Status

- The iOS app builds with current Xcode; the welcome, log-in and sign-up
  screens are redesigned.
- `Constants.server` still points to the old hosted server, which may be
  offline: point it at your local server.
- Some profile endpoints still have their JWT check commented out.

## My Contributions

> *This was a group project (team of 5). My personal contributions:*

- Built the SwiftUI frontend screens: LoginPage, RegistrationView, HomePage, FirstPage, GroupBoardView, MessageView, and related views
- Integrated the existing REST backend with the iOS frontend - connecting authentication, profile, group, and messaging endpoints to their corresponding UI screens
- Implemented ProfileFetch for retrieving and displaying user profile data

## Team

Built by team iOS-10 at Fontys University of Applied Sciences, Semester 3
(2024), for educational purposes.

<details>
<summary>Before the redesign</summary>
<img src="docs/screenshots/before-first-page.png" alt="The old start screen" width="250" />
</details>
