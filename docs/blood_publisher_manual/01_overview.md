# Overview and Capabilities

**Blood Publisher** (`blood_publisher`, CLI binary `hpub`) discovers Markdown books across your Hero repositories, builds them into single-file web pages and PDFs with `hdocs`, and serves them over binary HTTP RPC with automatic live reload, curated reader sites, unguessable secret links, and privacy-first reading analytics.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hpub` is one of them.

When a book's sources change on disk or on the Forge, Publisher rebuilds it in the background without touching your source files and notifies open reader tabs over Server-Sent Events (SSE) so browsers reload in place at the reader's current position.

## What Blood Publisher Does

| Capability | Description | Where You Use It |
|---|---|---|
| **Automatic book discovery** | Scans `$PATH_CODE` on demand for `.collection_docs` collections and `booklet.toml` books (including pre-built `ready.html`/`ready.pdf` folders). | `All books` tab, `hpub list` |
| **Non-destructive publishing** | Runs `hdocs build --keep-source --no-publish` across 3 background workers, pre-compressing `.html.gz` once for zero-overhead serving. | `Publish` button, `hpub publish`, `hdocs build` |
| **Automatic Forge sync** | Polls Forgejo on a configurable schedule (default every 5 minutes), pulls clean checkouts of repositories with published books, and rebuilds stale pages. | `Check for new versions`, `hpub pull`, `hpub schedule` |
| **Curated reader sites** | Groups chosen books into titled sections at `/<site>/` with per-book HTML, PDF, or both, custom cover cards, and optional per-site reader logins. | `Sites` tab, `Site` editor, `hpub sites` |
| **Secret links** | Creates single or batch (up to 200) unguessable 130-bit token URLs (`/v/<token>/`) that open a book or an entire site without a login, with optional expiry dates and tags. | `Secret links` tab, `New link` modal |
| **Privacy-first analytics** | Measures views, distinct readers, active reading time per chapter, time zone, device, and referrer without cookies or client storage; automatically excludes local Hero admins and preview bots. | `Who read what` view |
| **Zero-port web delivery** | Opens no TCP port of its own; serves HTTP through `webrpc` on `rpc_bin.sock` so `hero_proxy` can bind any custom domain and TLS certificate locally or across Heros. | `hero_proxy` `http_rpc`, `hpub fetch` |

## The Publisher App in Hero Navigator

Blood Publisher ships its native desktop interface (`services/blood_publisher/happs2/publisher`) embedded inside the `hpub` binary. Hero Navigator (`hnav`) loads the app directly from the running service, whether the publisher runs on your local machine or on a remote Hero granted access via `hero_router`.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 1: The Sites tab in Publisher shows curated reader portals, book counts, access mode, active state, and the Forge auto-refresh schedule." -->
![Publisher Sites overview](./img/02_sites_overview.png)

The **All books** tab lists every discovered book across your repositories, showing its repository name, canonical book ID, current publication state (`Not published`, `Published`, or `Changed since`), and a one-click **Publish** button.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 2: The All books tab indexes every .collection_docs book across local repositories with live search and one-click publishing." -->
![Publisher All books catalog](./img/01_all_books.png)

## How Publisher Fits Into the Hero Stack

Blood Publisher connects four standard Hero components without requiring external web servers, databases, or CI pipelines:

- **`hdocs` (`blood_doc_generator`):** Compiles Markdown book directories into standalone HTML ebooks and PDFs. Running `hdocs build . --format ebook` automatically notifies `blood_publisher` to publish the result (pass `--no-publish` to skip).
- **`hero_proc`:** Supervises `hpub --server` as a managed background daemon with log capture and restart controls.
- **`hero_router`:** Routes binary RPC calls on `rpc_bin.sock` for local tools, the Navigator app, and authorized remote Heros.
- **`hero_proxy`:** Terminates TLS on public domains and forwards browser requests over `http_rpc` to `blood_publisher` (locally or across a peer Hero).
