# The Grid macOS App Plan

Date: 2026-02-08
Target OS: macOS 14+
Distribution: Direct download (not App Store)

## Goal
Build a native macOS app that lists active listening ports and processes, allows opening served URLs, and can kill ports with explicit permission each time. Provide a Postgres 14 database manager with core PGAdmin-like functionality for a developer workflow.

## Product Scope
### Ports Dashboard (MVP)
- Show all listening ports with:
  - PID
  - Process name
  - User
  - Protocol
  - Local address
  - Detected URL (if HTTP/HTTPS)
- Actions:
  - Open URL in default browser
  - Kill port (permission prompt each time)
- Filters:
  - Port number
  - Process name
  - Protocol
- Refresh:
  - Auto refresh while app is running
  - Manual refresh button
  - “Last sync: <timestamp>” displayed at top; clicking triggers immediate refresh

### URL Detection
- Heuristic URL building: `localhost:<port>`
- Optional HTTP probe with short timeout (300–500ms) to confirm HTTP/HTTPS
- Status badges: HTTP, HTTPS, Unknown

### Database Manager (Postgres 14)
- Connection profiles (host, port, user, database)
- Credentials stored in Keychain
- Browse:
  - Databases
  - Schemas
  - Tables
  - Columns
- Table data viewer:
  - Paging
  - Basic filtering
- CRUD operations:
  - Insert, update, delete rows
- SQL runner:
  - Execute queries
  - Render result table
  - Surface errors cleanly
- Basic schema changes:
  - Create/alter/drop tables via SQL editor (UI helpers optional)

## UX Structure
- Native macOS toolbar + sidebar layout
- Sidebar sections:
  - Ports
  - Database
  - Settings
- Toolbar actions:
  - Refresh
  - Auto-Refresh toggle
  - Open URL (contextual)
  - Kill Port (contextual)
  - Connect DB (contextual)
- Ports view:
  - Top summary + last sync timestamp
  - Search/filter
  - List with expandable details (no deep inspection)
- Database view:
  - Left pane tree (databases → schemas → tables)
  - Right pane table grid + SQL editor

## Technical Architecture
- UI: SwiftUI with AppKit bridges where needed
- Services layer:
  - Shell command runner
  - Port scanner
  - HTTP probe
  - DB service
- Parsers:
  - `lsof` output
  - `netstat` output
  - `ps` output
- Security:
  - Authorization Services for kill action
  - Keychain for DB credentials

### Port and Process Discovery
Primary commands:
- `lsof -i -P -n`
- `netstat -anv`
- `ps -p <pid> -o ...`

### Kill Port
- Default: `kill -TERM <pid>`
- Fallback: `kill -KILL <pid>`
- Permission prompt every time

### HTTP Detection
- Probe `http://localhost:<port>` with short timeout
- If HTTPS is suspected, try `https://localhost:<port>`
- Do not block UI; run probes asynchronously

## Refresh Behavior
- Default interval: 3 seconds
- Manual refresh updates list and timestamp immediately
- Auto-refresh toggle in Settings

## File Layout (Modular)
- `App/`
  - App entry and global state
- `UI/`
  - `Ports/`
  - `Database/`
  - `Settings/`
- `ViewModels/`
  - Ports, Port Details, Database
- `Domain/`
  - PortInfo, ProcessInfo, DbConnection
- `Services/`
  - PortScanner, ShellRunner, HttpProbe, DbService
- `Parsers/`
  - LsofParser, NetstatParser, PsParser
- `Security/`
  - AuthorizationService, KeychainService
- `Utils/`
  - TimestampFormatter, Debouncer

## Milestones and Acceptance Criteria
### Milestone 1: Ports MVP
- Ports list renders within 2 seconds on first load
- Auto refresh every 3 seconds
- Manual refresh updates timestamp immediately
- Kill port prompts and succeeds for user-owned processes
- URL open works for detected HTTP services

### Milestone 2: URL Detection
- HTTP probe is async and non-blocking
- Local dev servers show valid URL when running
- Status badge displays HTTP/HTTPS/Unknown

### Milestone 3: Database Manager Core
- Connect to Postgres 14 on localhost
- Browse schema and table metadata
- CRUD operations reflected immediately
- SQL runner shows results and errors

### Milestone 4: Settings & Polish
- Auto refresh toggle and interval setting
- Settings persist between launches
- UI remains responsive during refresh

## Risks and Mitigations
- Port detection inconsistencies:
  - Use multiple sources (`lsof`, `netstat`) and reconcile
- Permission prompts:
  - Clear user messaging on each kill action
- HTTP probe false positives:
  - Conservative timeouts; allow user to open anyway
- DB performance for large tables:
  - Paging + limits by default

## Next Steps
1. Convert plan into a task breakdown with per-module Swift files.
2. Scaffold the macOS project with the proposed file structure.
3. Implement Milestone 1.
