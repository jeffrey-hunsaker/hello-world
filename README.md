# Consulting Book of Work

A single-page, dependency-free HTML application for tracking a consulting book
of work: engagements, backlog, consultants, and stakeholders, plus a
Gantt-style dashboard of ongoing and planned engagements.

## Running it

No build step or server required — open `index.html` directly in a browser
(Chrome or Edge recommended for full file-save support), or serve the folder
with any static file server, e.g.:

```bash
python3 -m http.server 8000
```

then visit `http://localhost:8000/`.

## Data storage

All entities and their relationships live in a single JSON document (see
`data/sample-data.json` for the shape: `engagements`, `backlog`,
`consultants`, `stakeholders`). The app seeds itself from bundled sample data
on first load.

- **Autosave**: every change is saved to the browser's `localStorage`
  automatically, so your work persists across reloads even without picking a
  file.
- **Open File / Save**: in browsers that support the File System Access API
  (Chrome, Edge), use **Open File** to load a JSON file from disk and **Save**
  to write changes straight back to it — this is the recommended way to keep
  a real, shareable local file as the source of truth.
- **Import / Export**: universal fallback for any browser — **Export**
  downloads the current data as a `.json` file, **Import** loads a `.json`
  file you select.
- **Load Sample**: resets the working data back to the bundled sample set.

## Features

- **Dashboard** — summary stats and a Gantt-style timeline of engagements,
  color-coded by status (planned / ongoing / on-hold / completed), filterable
  by status. Click any bar to drill into that engagement's full details,
  including linked consultants, stakeholders, and backlog items.
- **Engagements** — create, edit, and delete engagements; assign consultants
  and stakeholders via multi-select.
- **Backlog** — create, edit, and delete backlog items; optionally link each
  one to an engagement, or leave it unassigned in the general backlog pool.
- **Consultants** / **Stakeholders** — create, edit, and delete records; each
  list shows which engagements they're currently tied to.

Deleting a consultant or stakeholder removes them from any engagements they
were assigned to; deleting an engagement unassigns (but does not delete) any
backlog items linked to it.
