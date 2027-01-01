# Architecture and Runtime Design

Blood Publisher is a single native Blood binary (`hpub`) combining a multi-domain binary RPC server, an embedded HTTP-over-RPC web server (`webrpc`), four background worker loops, SQLite-backed persistence, and the embedded Hero Navigator app (`happs2/publisher`).

## Contract Surface Across Domains

Blood Publisher exposes **55 RPC methods** over `rpc_bin.sock`: 50 service-specific methods across `books`, `publish`, `sites`, and `links` (combining custom RPCs and generated OSIS `[rootobject]` CRUD operations on `Site` and `Link`), plus 5 `webrpc` HTTP transport methods in the `http` domain.

```chart
type   = "bar"
title  = "RPC Methods per OSchema Domain (55 Total)"
x      = ["books", "publish", "sites", "links", "http"]
width  = 860
height = 420

[[series]]
name = "Service RPCs"
data = [3, 9, 5, 7, 5]

[[series]]
name = "Generated Rootobject CRUD"
data = [0, 0, 13, 13, 0]
```

## Authorization Boundary

Every RPC call arrives at `rpc_bin.sock` with a verified `rpcbin.SessionInfo` from `hero_router`:

- **Management domains (`books`, `publish`, `sites`, `links`):** Restricted strictly to the local Hero (`who.box`), local Hero admins, and peer routers explicitly granted access in `hero_router`. Anonymous calls are rejected with JSON-RPC error `-32054`.
- **Web domain (`http`):** Accepts anonymous requests forwarded by `hero_proxy`, then enforces per-route access control inside `Site.Books`:
  - `/v/<token>/` validates the active token (no login required).
  - `/<site>/` checks `site.enabled`, then allows open sites or verifies per-site Basic Auth hashes.
  - `/` allows local Hero admins directly, and checks `BLOOD_PUBLISHER_LOGINS` (`open` or Basic Auth) for visitors arriving through a proxy door.

<!-- mdbooklet:page-break -->

## System Architecture Map

The mind map below shows how `blood_publisher` connects its five OSchema domains, background workers, storage artifacts, and delivery paths.

```mindmap
# Blood Publisher (hpub)
- OSchema Domains
  - books (Catalog scan)
  - publish (Build queue & Forge sync)
  - sites (Curated portals & logins)
  - links (130-bit tokens & analytics)
  - http (webrpc zero-port server)
- Background Workers
  - 3x hdocs Build Workers
  - Forge Schedule Ticker
  - Hourly Reader & Retention Tender
  - SQLite Store Flusher
- Delivery Surfaces
  - Root Catalog (/)
  - Curated Sites (/<site>/)
  - Secret Links (/v/<token>/)
  - Live Reload SSE (/_events)
- Storage ($PATH_VAR/blood_publisher)
  - blood_publisher.sqlite (Sites, Links, Views)
  - books/ & reader/ (.html + .html.gz)
  - pdf/ & pdf_wanted/
  - logins/ (Salted password hashes)
```

<!-- mdbooklet:avoid-break-start -->

## Concurrency and Background Tasks

When `hpub --server` starts, it spawns four coordinated background task groups alongside the RPC listener — all cancelled cleanly on `SIGTERM`/`SIGINT`:

| Task | Responsibility |
|---|---|
| **Publish workers** (`3×`, `publisher.publish.work`) | Dequeue books from the deduplicated build queue, invoke `hdocs` (10-minute timeout) in isolated `work/<worker>/` folders, pre-compress `.html.gz`, generate reader-scripted copies, and emit SSE reload events (`news` and `site_news`). |
| **Schedule ticker** (`1×`, `publisher.publish.keep_time`) | Checks `schedule` minutes (default `5`) and runs `repo_pull` + `publish_refresh` when due. |
| **Reader & retention tender** (`1×`, `publisher.measure.tend`) | On startup, ensures every published book has a reader copy matching the current Blake3 hash of the analytics/`Copy` scripts; then purges view records older than 13 months every hour. |
| **Store flusher** (`1×`, `store.keep_on_disk`) | Persists OSIS store state cleanly to `blood_publisher.sqlite` (opened with 4 SQLite reader connections). |

<!-- mdbooklet:avoid-break-end -->

## HTTP Route Map

| Path Pattern | Method | Handler Behavior |
|---|---|---|
| `/` | `GET`, `HEAD` | Dynamically generated HTML index of all discovered books grouped by repository (`Cache-Control: no-cache`). |
| `/_events` | `GET` | SSE stream (`news`) broadcasting the URL of each newly updated book. |
| `/<book_id>.html` | `GET`, `HEAD` | Pre-compressed plain ebook from `books/` with `x-hero-publisher: 1` and `x-content-type-options: nosniff`. |
| `/<site>/` | `GET`, `HEAD` | Curated site landing page rendered from `Site` sections and book metadata. |
| `/<site>/_background.jpg` | `GET`, `HEAD` | Embedded site background image (`Cache-Control: private, max-age=86400`). |
| `/<site>/_events` | `GET` | Scoped SSE stream (`site_news`) emitting `*` on book updates. |
| `/<site>/<slug>/` | `GET`, `HEAD` | Reader edition from `reader/` (with analytics beacon + `Copy` buttons). |
| `/<site>/<slug>/<id>.pdf` | `GET`, `HEAD` | Generated PDF from `pdf/`, recording a PDF open event when counted. |
| `/<site>/<slug>/_picture` | `GET`, `HEAD` | Book card picture served with sandboxed `Content-Security-Policy`. |
| `/v/<token>/...` | `GET`, `HEAD`, `POST` | Secret link router serving either one book (`html`/`pdf`) or an entire enabled site, with `no-referrer` and `noindex, nofollow`. |
| `.../_seen` | `POST` | Analytics beacon endpoint ingesting active reading seconds and per-chapter dwell times. |

<!-- mdbooklet:page-break -->

## On-Disk Data Layout

All runtime state lives under `$PATH_VAR/blood_publisher/` (default `~/hero/var/blood_publisher/`):

```text
~/hero/var/blood_publisher/
├── blood_publisher.sqlite   # Site, Link, and View tables (OSIS + analytics)
├── books/                   # Plain HTML ebooks (<id>.html and <id>.html.gz)
├── reader/                  # Reader-scripted ebooks (<id>.html and <id>.html.gz)
├── pdf/                     # Generated PDFs (<id>.pdf)
├── pdf_wanted/              # Marker files requesting PDF generation on rebuild
├── made/                    # Build start timestamps (nanoseconds) for staleness checks
├── logins/                  # Per-site salted password hashes (named by Site sid)
├── work/                    # Per-worker ephemeral hdocs staging directories (0, 1, 2)
├── schedule                 # Auto-pull interval in minutes (integer; 0 disables)
├── address                  # Public https:// base URL for secret links
├── repos_seen               # Last Forgejo updated_at timestamp + pending repo queue
└── reader.version           # Blake3 digest of injected analytics + Copy scripts
```

<!-- mdbooklet:page-break -->
