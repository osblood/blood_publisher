# Architecture and Runtime Design

Blood Publisher is a single native Blood binary (`hpub`) combining a multi-domain binary RPC server, an embedded HTTP-over-RPC web server (`webrpc`), its background tasks, settings in Foundry with a fast copy in SQLite, and the embedded Hero Navigator app (`happs2/publisher`).

## Contract Surface Across Domains

| Domain | What it does | In Foundry |
|---|---|---|
| `books` | Which books there are | |
| `publish` | Make, refresh and take away; the temp space | Books on the first page |
| `sites` | Sites, what is missing, logins | Sites |
| `links` | Secret links, and who read what | Links |
| `brands` | Brands and their files | `brands/<name>/` |
| `sources` | Where books come from | Sources |
| `problems` | What went wrong, and trying it again | |
| `readers` | The rows of logins. Only the service uses it | Hashes of passwords |
| `vfs` | Each site as a drive | |
| `http` | The web pages, for a proxy | |

## Authorization Boundary

Every RPC call arrives at `rpc_bin.sock` with a verified `rpcbin.SessionInfo` from `hero_router`:

- **Management domains (all but `http` and `readers`):** Restricted strictly to the local Hero (`who.box`), local Hero admins, and peer routers explicitly granted access in `hero_router`. Anonymous calls are rejected with JSON-RPC error `-32054`.
- **Web domain (`http`):** Accepts anonymous requests forwarded by `hero_proxy`, then enforces per-route access control inside `Site.Books`:
  - `/v/<token>/` validates the active token (no login required).
  - `/<site>/` checks `site.enabled`, then allows open sites or verifies per-site Basic Auth hashes.
  - `/` allows local Hero admins directly, and checks `BLOOD_PUBLISHER_LOGINS` (`open` or Basic Auth) for visitors arriving through a proxy door.

## The parts

![From the source of a book to its reader](svg/parts.svg)

<!-- mdbooklet:avoid-break-start -->

## Concurrency and Background Tasks

When `hpub --server` starts, it starts these background tasks alongside the RPC listener — all cancelled cleanly on `SIGTERM`/`SIGINT`:

| Task | Responsibility |
|---|---|
| **Publish workers** (`3×`, `publisher.publish.work`) | Dequeue books from the deduplicated build queue, invoke `hdocs` (10-minute timeout) in isolated `work/<worker>/` folders, pre-compress `.html.gz`, generate reader-scripted copies, and emit SSE reload events (`news` and `site_news`). |
| **Schedule ticker** (`1×`, `publisher.publish.keep_time`) | Checks `schedule` minutes (default `5`); takes what is new of all sources, then runs `repo_pull` + `publish_refresh`. |
| **Tender** (`1×`, `publisher.publish.tend`) | Every 5 seconds: follows the brands in Foundry, and makes what is needed and not there. Every minute: looks for problems of sites, brands and sources. Every hour: removes what nobody needs. |
| **Foundry sync** (`1×`, `foundry_rows.keep`) | Writes changed rows to the repository `publisher` after 1 second, and takes what changed there. |
| **Reader & retention tender** (`1×`, `publisher.measure.tend`) | On startup, ensures every published book has a reader copy matching the current Blake3 hash of the analytics/`Copy` scripts; then purges view records older than 13 months every hour. |
| **Store flusher** (`1×`, `store.keep_on_disk`) | Writes the fast copy of the settings to `blood_publisher.sqlite` (opened with 4 SQLite reader connections). |

<!-- mdbooklet:avoid-break-end -->

## HTTP Route Map

| Path Pattern | Method | Handler Behavior |
|---|---|---|
| `/` | `GET`, `HEAD` | Dynamically generated HTML index of all discovered books grouped by repository (`Cache-Control: no-cache`). |
| `/_events` | `GET` | SSE stream (`news`) broadcasting the URL of each newly updated book. |
| `/<book_id>.html` | `GET`, `HEAD` | Pre-compressed plain ebook from `books/` with `x-hero-publisher: 1` and `x-content-type-options: nosniff`. |
| `/<site>/` | `GET`, `HEAD` | Curated site landing page rendered from `Site` sections and book metadata. |
| `/<site>/_background.jpg` | `GET`, `HEAD` | Embedded site background image (`Cache-Control: private, max-age=86400`). |
| `/<site>/_brand/<file>` | `GET`, `HEAD` | Style sheets, pictures and fonts of the brand of the site. Never its rules, templates or pages. |
| `/<site>/_events` | `GET` | Scoped SSE stream (`site_news`) emitting `*` on book updates. |
| `/<site>/<slug>/` | `GET`, `HEAD` | Reader edition from `reader/` (with analytics beacon + `Copy` buttons). |
| `/<site>/<slug>/<id>.pdf` | `GET`, `HEAD` | Generated PDF from `pdf/`, recording a PDF open event when counted. |
| `/<site>/<slug>/_picture` | `GET`, `HEAD` | Book card picture served with sandboxed `Content-Security-Policy`. |
| `/v/<token>/...` | `GET`, `HEAD`, `POST` | Secret link router serving either one book (`html`/`pdf`) or an entire enabled site, with `no-referrer` and `noindex, nofollow`. |
| `.../_seen` | `POST` | Analytics beacon endpoint ingesting active reading seconds and per-chapter dwell times. |

<!-- mdbooklet:page-break -->

## On the disk

![In Foundry, in the statistics, and in the temp space](svg/what_is_where.svg)

```text
~/hero/var/blood_publisher/
├── blood_publisher.sqlite   # a fast copy of the rows that are in Foundry
├── stats.sqlite             # who read what, and the problems
├── address                  # the web address of this publisher
├── schedule                 # how often to look for new versions, in minutes
├── repos_seen               # how far it looked on the Forge
└── temp/                    # all that is made or copied. May be deleted
```

See [The temp space](03_guides/09_the_temp_space.md) for what is in `temp`.
