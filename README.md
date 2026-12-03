# OpenParliament

**A SwiftUI civic-transparency app that links members of Parliament, the bills they shape and the budgets those bills fund — backed by a local PostgreSQL database.**

![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-iOS%2017%2B-4F86BE?logo=apple&logoColor=white)
![Node.js](https://img.shields.io/badge/Node.js-20%2B-339933?logo=nodedotjs&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-15-4169E1?logo=postgresql&logoColor=white)

Attendance registers, bill texts, budget documents and audit reports are public, but scattered across PDFs and portals. OpenParliament gathers them into one calm, neutral app where every record links to the related ones: a bill shows who spoke on it and which scheme funds it; a scheme shows how much of its allocation was actually spent and what the auditor found.

> All members, parties, constituencies, bills, schemes and audit findings in the dataset are **illustrative** and do not describe any real person, party or report.

---

## Contents

- [Screenshots](#screenshots)
- [Features](#features)
- [Architecture](#architecture)
- [Getting started](#getting-started)
- [REST API](#rest-api)
- [Database](#database)
- [Project structure](#project-structure)
- [Testing](#testing)
- [Documentation](#documentation)

---

## Screenshots

<table>
  <tr>
    <td align="center"><img src="Docs/screenshots/app/01-overview.png" width="200"><br><b>Overview</b></td>
    <td align="center"><img src="Docs/screenshots/app/12-mps.png" width="200"><br><b>MPs</b></td>
    <td align="center"><img src="Docs/screenshots/app/13-mp-profile.png" width="200"><br><b>MP profile</b></td>
    <td align="center"><img src="Docs/screenshots/app/15-compare.png" width="200"><br><b>Compare members</b></td>
  </tr>
  <tr>
    <td align="center"><img src="Docs/screenshots/app/16-bills.png" width="200"><br><b>Bills</b></td>
    <td align="center"><img src="Docs/screenshots/app/17-bill-detail.png" width="200"><br><b>Bill detail</b></td>
    <td align="center"><img src="Docs/screenshots/app/23-budget.png" width="200"><br><b>Budget</b></td>
    <td align="center"><img src="Docs/screenshots/app/24-scheme-detail.png" width="200"><br><b>Scheme detail</b></td>
  </tr>
  <tr>
    <td align="center"><img src="Docs/screenshots/app/03-parties.png" width="200"><br><b>Parties</b></td>
    <td align="center"><img src="Docs/screenshots/app/06-committee-detail.png" width="200"><br><b>Committee</b></td>
    <td align="center"><img src="Docs/screenshots/app/08-speech-detail.png" width="200"><br><b>Speech</b></td>
    <td align="center"><img src="Docs/screenshots/app/22-following-stage-change.png" width="200"><br><b>Following</b></td>
  </tr>
</table>

Every screen is in [`Docs/screenshots/app`](Docs/screenshots/app). These are captured by the UI tests on each CI run, so they always match the code; the originals from the first version are in [`Docs/screenshots`](Docs/screenshots).

## Features

| Tab | What you can do |
| --- | --- |
| **Overview** | Parliament at a glance — members in each House, bills pending, average attendance — a chart of where the bills stand, the latest legislative activity, the least-utilised schemes, and links to parties, committees, speeches, the comparison tool and the glossary. Its search field searches **everything**: members, bills, schemes, speeches and committees, matching every word of the query. |
| **MPs** | Search by name, constituency, state, party or committee; filter by House and party; sort by name, attendance, questions asked or constituency. Profiles show attendance across every session the member sat in as a chart, the trend since their first session, questions asked, party and committees (each a link), the bills they engaged with and in what capacity, and every speech on record. **Compare** puts two members side by side. |
| **Bills** | Bills ordered by most recent activity, or by date introduced, stage or title; filter by stage and House. Each bill has a four-stage stepper, a plain-language summary and key points, dated history, the committee it was referred to, its sponsor, co-sponsors and committee members, the members who spoke and what they said, the budget schemes that fund it, and how many devices follow it. |
| **Budget** | Schemes with their utilisation, searchable, sortable by allocation, utilisation or unspent amount, and filterable to those with an audit observation. Each scheme shows allocated, spent and unspent totals, an allocation-vs-expenditure chart for up to five financial years, a year-by-year table, any CAG audit observation and the bills that enable it. |
| **Following** | Bills you follow, saved to the database and kept in sync. Stage changes since you last looked appear at the top; recent stage events and speeches on your bills follow. Swipe to unfollow. |

**Other screens** — party and committee pages, a speech archive with full-text search and a procedure filter, a speech page with the full excerpt and the rest of the debate, a legislative activity timeline, Settings, About (how every figure is worked out) and a glossary of parliamentary terms.

Everything links across screens: bill → member, bill → committee, bill → scheme, scheme → bill, member → party, member → committee, speech → bill.

**Resilience**

- Following a bill updates the UI immediately, then writes to the database. If the write fails, the change rolls back and a notice explains why.
- If the server can't be reached at launch, the app shows a clear error with **Try again** and **Use offline data**. Offline mode loads the same records bundled with the app and shows a banner with a Retry button.
- Follows made offline are kept on the device and sent to the server the next time it answers.
- Pull to refresh on every list.

**Stage alerts** — the app remembers the stage each followed bill was at. When a bill has moved by the next load, it is listed under *Stage changes* in Following and, if alerts are turned on in Settings, a local notification is posted. *Settings → Preview a stage alert* replays a real change for demonstrations.

## Architecture

![Architecture](Docs/diagrams/architecture.png)

- **SwiftUI client** — views read from a single `@Observable` `ParliamentStore`, injected with `.environment`. The store calls `ParliamentAPI` (URLSession + async/await) and maps wire DTOs onto the app's models.
- **Node.js REST API** — a small `node:http` server with a hand-written router. Repositories build each record, with its child rows already nested, in one SQL statement using `json_build_object` and `json_agg`.
- **PostgreSQL** — the only component holding data. Schema in third normal form, with enum types, CHECK constraints and derived views.

### Data flow

![Data flow](Docs/diagrams/dataflow.png)

## Getting started

### Requirements

- macOS with **Xcode 26** (iOS 17+ SDK)
- **PostgreSQL 15** — `brew install postgresql@15`
- **Node.js 20+**

### 1. Database

```bash
brew services start postgresql@15
```

```bash
cd Server
npm install
npm run db:setup
```

`db:setup` creates the `openparliament` database (if needed), applies the schema and loads the seed data. Re-running it resets the database.

### 2. API server

```bash
cd Server
npm start
```

The API listens on `http://localhost:8080`. Check it with:

```bash
curl http://localhost:8080/api/health
```

### 3. App

Open `OpenParliament.xcodeproj` in Xcode and run the **OpenParliament** scheme on an iPhone simulator. The simulator reaches the server at `localhost`.

**On a physical iPhone**, open **Settings** (the gear on Overview or Following) → **Server**, enter your Mac's address on the same Wi-Fi network (for example `192.168.1.20:8080`), tap **Test connection**, then **Connect and reload**.

### Configuration

| Setting | Where | Default |
| --- | --- | --- |
| Server port / host | `PORT`, `HOST` env vars | `8080`, `0.0.0.0` |
| Database | `PGDATABASE` (plus standard `PGHOST`, `PGUSER`, `PGPASSWORD`) | `openparliament` |
| App server URL | Settings sheet in the app, or `OPENPARLIAMENT_API_URL` launch env var | `http://localhost:8080` |

## REST API

| Method | Endpoint | Description |
| --- | --- | --- |
| GET | `/api/health` | Server and database status |
| GET | `/api/snapshot` | Members, bills, schemes and speeches in one response (used at launch) |
| GET | `/api/mps`, `/api/mps/:id` | Members with attendance history, committees and bill engagements |
| GET | `/api/bills`, `/api/bills/:id` | Bills with key points, stage history and linked schemes |
| GET | `/api/schemes`, `/api/schemes/:id` | Schemes with yearly spend and CAG finding |
| GET | `/api/speeches?mp=&bill=` | Speeches, optionally filtered by member and/or bill |
| GET | `/api/search?q=` | Full-text search: speeches and bills ranked by relevance (stemmed, with highlighted excerpts), plus members and schemes by name |
| GET | `/api/follows` | Bills followed by the calling device |
| PUT | `/api/follows/:billID` | Follow a bill (idempotent) → `204` |
| DELETE | `/api/follows/:billID` | Unfollow a bill → `204` |
| GET | `/api/stats/followers` | Follower count per bill |

Follow endpoints require an `X-Device-ID` header containing a UUID. The app generates one per install and stores no personal data.

## Database

![Entity–relationship diagram](Docs/diagrams/er.png)

17 tables, 3 enum types (`house_name`, `bill_stage`, `engagement_role`) and 3 views. `bills` and `speeches` carry a generated `tsvector` column with a GIN index for `/api/search`.

| View | Computes |
| --- | --- |
| `mp_attendance_summary` | Mean attendance per member |
| `scheme_utilisation` | Total allocation, actual spend, unspent and utilisation % per scheme |
| `bill_follower_counts` | Followers per bill |

The schema lives in [`Server/db/schema.sql`](Server/db/schema.sql).

### Seed data

The bundled dataset has **24 members** (17 Lok Sabha, 7 Rajya Sabha) across five parties and independents, **23 committees**, **14 bills** at every stage in both Houses, **14 budget schemes** over up to five financial years (2021–22 to 2025–26), **89 floor speeches** and **12 sessions** of attendance (Budget 2022 to Winter 2025). Every cross-reference holds — every speech on a bill is by a member on the record for it, every committee member sits on the committee the bill was referred to — and the unit tests check it.

[`Server/db/seed.sql`](Server/db/seed.sql) is **generated** from the app's own fixtures (`OpenParliament/Data/Sample*.swift`), so the database and the app's offline data never drift apart. After editing the fixtures:

```bash
cd Server
./tools/generate-seed.sh
npm run db:setup
```

The generator runs on macOS (Xcode) or Linux (swift.org toolchain). CI regenerates the seed on every push and fails on `main` if the committed file is out of date.

## Project structure

```
OpenParliament/
├── OpenParliament/                  iOS app
│   ├── App/                         OpenParliamentApp, RootTabView (loading / error / offline states)
│   ├── Models/                      MP, Bill, BudgetScheme, Speech, Committee, shared vocabulary
│   ├── Data/
│   │   ├── ParliamentStore.swift    @Observable store: loading, follows, joins, search, aggregates
│   │   ├── FollowLedger.swift       offline follow queue and stage-change tracking
│   │   ├── Remote/                  ParliamentAPI, DTOs, APIConfiguration, DeviceIdentity
│   │   └── Sample*.swift, Fixture   bundled dataset (offline, previews, seed source)
│   ├── Features/                    Overview/, MPs/, Bills/, Budget/, Following/, Parties/,
│   │                                Committees/, Speeches/, Activity/, Settings/, About/, Onboarding/
│   ├── Components/                  Chrome/ (badges, tiles, stepper, banners), Rows/
│   ├── Navigation/                  typed navigation destinations and routes
│   └── Support/                     Theme tokens, formatting, button style, appearance, stage alerts
├── OpenParliamentTests/             unit tests (Swift Testing)
├── OpenParliamentUITests/           UI tests that tour every screen and capture screenshots
├── Server/
│   ├── db/                          schema.sql, seed.sql, setup.sh
│   ├── src/                         index.js, routes.js, http.js, db.js, config.js
│   │   └── repositories/            members, bills, schemes, speeches, follows, search
│   ├── test/api.test.js             end-to-end API tests
│   └── tools/                       seed generator
├── .github/workflows/ci.yml         seed, API tests, iOS build and tests
└── Docs/                            report, poster, screenshots, diagrams
```

## Testing

### App

In Xcode, **Product → Test** (⌘U) on the **OpenParliament** scheme, or:

```bash
xcodebuild test -project OpenParliament.xcodeproj -scheme OpenParliament \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
```

- **Unit tests** (`OpenParliamentTests`, Swift Testing) check the dataset's integrity (unique IDs, every reference resolving, one sponsor per bill from its own House, speakers on the record for the bills they spoke on, committee members on the referring committee, ordered stage histories), the store's joins, aggregates and search, offline follows and their persistence, stage-change detection, server payload mapping, and the formatting helpers.
- **UI tests** (`OpenParliamentUITests`) launch the app against an address nothing listens on, continue offline from the *Server unavailable* screen, and walk every tab and detail screen — following a bill, previewing a stage alert, searching and comparing members — attaching a screenshot at each step.

### API

With the database seeded and the server running:

```bash
cd Server
npm test
```

The end-to-end suite checks the health endpoint, the nested snapshot, member, bill and scheme detail, 404 and 405 handling, speech filtering, full-text search (stemming, ranking, highlighting, literal wildcards), the follow/unfollow round trip through the database (including idempotency and follower counts) and device-ID validation.

### Continuous integration

[`.github/workflows/ci.yml`](.github/workflows/ci.yml) runs on every push: it regenerates `seed.sql` from the Swift fixtures on Linux, loads it into PostgreSQL and runs the API tests, and builds the app and runs the unit and UI tests on a macOS runner. On feature branches it commits the regenerated seed and fresh screenshots back to the branch.

## Documentation

- [`Docs/OpenParliament Project Report.docx`](Docs/OpenParliament%20Project%20Report.docx) — full project report (K. J. Somaiya School of Engineering template) with design, implementation, screenshots and testing
- [`Docs/poster/OpenParliament Poster.pdf`](Docs/poster/OpenParliament%20Poster.pdf) — A-series poster of functions, screens and data flow. Its source is [`poster.html`](Docs/poster/poster.html); re-export with `Docs/poster/export.sh`
- [`Docs/diagrams`](Docs/diagrams) — architecture, data-flow and ER diagrams (SVG sources + PNG)

---

Built by **Soumil Sinha** for *iOS App Development with SwiftUI* (Semester VII), Department of Computer Engineering, K. J. Somaiya School of Engineering.
