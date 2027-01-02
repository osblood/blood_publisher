# CLI Reference and Service Operations

`hpub` is a single-binary Hero app: it acts both as the background daemon (`hpub --server`) and as the administrative command-line client talking to the running service over `rpc_bin.sock`.

## Publisher Commands

All service commands connect to the running `blood_publisher` socket and return exit code `0` on success:

| Command | Description |
|---|---|
| `hpub list [TEXT]` | Lists all discovered books sorted by ID, optionally filtered by substring match on ID or title. Prefix: `*` published, `!` stale, blank unpublished. |
| `hpub publish <BOOK>` | Queues a book (by ID or local folder path such as `.`), waits for completion, and prints its published path (or compiler error on exit code `1`). |
| `hpub publish-all` | Queues every discovered book for background publishing and prints how many were queued. |
| `hpub refresh` | Queues only published books whose sources are newer than their last build (skipping books that failed within the past hour on unchanged sources). |
| `hpub remove <BOOK>` | Unpublishes a book and removes its HTML, gzip, reader copy, PDF, PDF marker, and build stamp. Source files are untouched. |
| `hpub sites` | Prints every configured site (`/name/`, title, enabled/open/login count) followed by any `site_check` warnings for missing books, HTML, PDFs, or pictures. |
| `hpub pull` | Queries Forgejo for pushed repositories containing published books, pulls clean checkouts, triggers `refresh`, and prints pulled repository names. |
| `hpub schedule [MINUTES]` | Prints or sets the automatic Forge pull-and-refresh interval in minutes (`0` disables; maximum `525600`; default `5`). Persists across restarts. |
| `hpub problems [WORD]` | What is wrong now, with what was said in full. Exit code `1` when there is an error. |
| `hpub again` | Makes every page again that somebody is shown, also of books that did not change. |
| `hpub brands` | Lists the brands, the sites that use them, and what is wrong in them. |
| `hpub brand-new <NAME> [FROM]` | Makes a brand, as the one that comes with the app or as a copy of another. |
| `hpub sources` | Lists the sources, their number of books, and what is wrong. |
| `hpub sync [NAME]` | Takes what is new of all sources, or of one. |
| `hpub temp` | Says how big the temp space is, and how many files nobody needs. |
| `hpub clean` | Removes those now. It also happens every hour. |
| `hpub fetch <PATH>` | Sends a `GET` request through the `http` binary RPC domain, prints status and headers to stderr, and writes the response body to stdout. |

<!-- mdbooklet:avoid-break-start -->

## Standard One-Binary Lifecycle Flags

| Flag | Purpose |
|---|---|
| `hpub --server` | Runs the RPC and HTTP server in the foreground. |
| `hpub --start` / `--stop` / `--restart` | Starts, stops, or restarts `hpub` under `hero_proc` (falls back to `screen` if `hero_proc` is unavailable; force with `--screen`). |
| `hpub --register` | Registers `hpub` with `hero_proc` without starting it. |
| `hpub --status` / `--list` / `--health` | Checks process state (`0` running, `3` stopped), lists running instances, or queries live health. Supports `--json`. |
| `hpub --logs [-n 200] [-f]` | Prints or follows recent service logs. |
| `hpub --version` / `--info` / `--meta` | Displays version, Hero service info (`--json` supported), or embedded schemas and happs JSON (`--meta`). |
| `hpub --delete` | Stops `hpub` and removes its `hero_proc` registration; binary and `$PATH_VAR/blood_publisher` data stay intact. |

<!-- mdbooklet:avoid-break-end -->

## Exposing Blood Publisher on the Web (`hero_proxy`)

Because `blood_publisher` opens no TCP port, [`hero_proxy`](https://forge.ourworld.tf/lhumina_code/hero_proxy) handles public domains and automatic TLS certificates and forwards requests over `http_rpc`.

On the machine running `hero_proxy` (as its admin), bind a domain to a local or remote `blood_publisher`:

```sh
# target: "blood_publisher" (local) or "<hero>/blood_publisher" (remote Hero)
curl -s --unix-socket ~/hero/var/sockets/local/hero_proxy/rpc.sock \
  http://x/api/proxy/rpc \
  -H 'Content-Type: application/json' \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "domain_add",
    "params": {
      "params": {
        "domain": "books.example.com",
        "target_type": "http_rpc",
        "target": "blood_publisher"
      }
    }
  }'
```

After binding the domain:

1. Set the public base address in **Publisher → Settings → Change** to `https://books.example.com` so copied secret links carry the public URL.
2. Decide whether `/` should remain closed to proxy traffic (default), require Basic Auth, or be open by setting `BLOOD_PUBLISHER_LOGINS` and running `hpub --restart`.

## Environment Variables and Secrets

| Variable / Secret | Default | Purpose |
|---|---|---|
| `PATH_CODE` | `~/hero/code` | Root directory scanned for Git repositories and `.collection_docs` collections. |
| `PATH_VAR` | `~/hero/var` | Parent directory for `$PATH_VAR/blood_publisher/` state and published pages. |
| `BLOOD_PUBLISHER_LOGINS` *(secret)* | *(unset)* | Controls proxy access to `/`: unset = deny, `user:pass ...` = Basic Auth, `open` = public. Read at startup (`hpub --restart` after changes). |
| `BLOOD_PUBLISHER_HIDDEN` *(setting)* | *(unset)* | How the names begin of repositories that `/` leaves out, e.g. `hero_ old_`. Their books stay published. Read at startup. |
| `FORGE_TOKEN` *(secret)* | *(required for pull)* | Forgejo API token read via `lab secrets get FORGE_TOKEN` during `repo_pull`. |

<!-- mdbooklet:page-break -->

## Troubleshooting

| Symptom | Likely Cause | Resolution |
|---|---|---|
| `403 Nobody has a login here yet` on `/` | `BLOOD_PUBLISHER_LOGINS` is unset when accessing `/` through `hero_proxy`. | Set `lab secrets set BLOOD_PUBLISHER_LOGINS ...` and run `hpub --restart`, or access a curated site (`/<site>/`) or secret link (`/v/<token>/`) instead. |
| `503 This is being made. Please try again in a minute.` | A secret link was just created for an unpublished book (or PDF) that is still building. | Wait a few seconds and reload; inspect build status with `hpub --logs -n 50` or `hpub publish <book>`. |
| Repository not updated by `hpub pull` | The checkout has modified tracked files or unpushed local commits. | Commit/push or stash local changes in that repo; Publisher intentionally skips dirty worktrees and retries on the next cycle. |
| Book stays at old version after editing | `hdocs` failed on the latest edit; Publisher kept the last working page and paused auto-retry for 1 hour. | Look in the tab **Problems**, or run `hpub problems`, for what `hdocs` said. Correct the book, and click **Make it again**. |
| `hpub list` does not show a new book | Missing `.collection_docs` marker (within 3 folders of repo root) or missing `booklet.toml`, or parent folder starts with `_` or `.`. | Verify `<repo>/docs/.collection_docs` and `<book>/booklet.toml` exist and are not under a skipped directory. |
| `hpub` socket does not answer | Service is stopped or not started yet. | Run `hpub --start` and check `hpub --status` and `hpub --logs`. |
