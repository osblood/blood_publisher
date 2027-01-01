# Getting Started: 5-Minute Walkthrough

This walkthrough takes you from starting `hpub` to opening the Publisher app in Hero Navigator (`hnav`), publishing your first book, checking its live HTTP route, and creating a shareable secret link.

## Prerequisites

Make sure the following Hero binaries are installed in `~/hero/bin`:

- `hpub` — built and installed from `blood_publisher` (`make install` or `make run`).
- `hdocs` — from `blood_doc_generator`, supporting `--keep-source` and `--no-publish`.
- `hnav` — Hero Navigator, to open the native Publisher app.
- `hero_router` and `hero_proc` — running on your Hero for RPC routing and process management.

## Step 1: Start the Publisher Service

Start `blood_publisher` under `hero_proc` and verify that it discovers books in your code directory (`$PATH_CODE`, defaulting to `~/hero/code`):

```sh
# Build, install, and start under hero_proc (from the blood_publisher repo)
make run

# Or start an already-installed binary
hpub --start
hpub --status
hpub list
```

In `hpub list`, each line begins with a status marker:

- Blank (` `) — discovered on disk, not yet published.
- `*` — published and up to date with its sources.
- `!` — published, but one or more source files are newer than the last build (`stale`).

## Step 2: Open Publisher in Hero Navigator

Launch the Publisher app directly with `hnav --app` during local work, or open **Publisher** from Hero Navigator's app launcher (which fetches the embedded happ directly from `hpub --meta`):

```sh
hnav --app ~/hero/code/blood_publisher/services/blood_publisher/happs2/publisher --light
```

To manage a publisher running on another Hero:

1. On the publisher's Hero, grant your workstation's `hero_router` key access to the `blood_publisher` service (`access_grant_set` or the Remote page in `hero_router`).
2. On your workstation, open **Publisher** in Hero Navigator and switch the target selector at the top bar from `This Hero (local)` to that Hero.

> **Security note:** Any remote router granted access to `blood_publisher` can manage sites, reader logins, and secret links. Grant access only to administrators who manage published content.

## Step 3: Publish Your First Book

You can publish any book in three equivalent ways:

1. **In the Publisher app:** Switch to **All books**, search for a book by title or repository, and click **Publish**.
2. **With `hpub`:** Pass either the book's canonical ID or its local directory path:

```sh
cd ~/hero/code/blood_publisher/docs/blood_publisher_manual
hpub publish .
```

3. **Directly with `hdocs`:** Building an ebook automatically notifies `blood_publisher` unless `--no-publish` is passed:

```sh
hdocs build . --format ebook
```

When `hpub publish` finishes, it prints the published HTTP path (for example `/blood_publisher/docs/blood_publisher_manual.html`).

## Step 4: Verify Routes and Sites

Check the live HTTP responses served over binary RPC without needing a browser or proxy using `hpub fetch`:

```sh
# Inspect the root index of all books on this Hero
hpub fetch /

# Verify a published book page
hpub fetch /blood_publisher/docs/blood_publisher_manual.html

# Inspect configured sites and any missing HTML/PDF/picture assets
hpub sites
```

To publish a curated portal for external readers:

1. Click **New site** in the top-right toolbar of Publisher.
2. Enter a **Title** (for example `Hero Documentation`) and a URL-safe **Address** (`hero-docs` — lowercase letters, digits, `_`, and `-`).
3. Click **Make site** to open the Site editor, turn **On: readers can open it** to active, add a section, add books, and click **Save**.

Saving immediately queues `site_publish` for any missing HTML or PDF outputs required by the site.

## Step 5: Create a Secret Link

To share a single book or an entire site without creating a reader username and password:

1. Click **New link** in the top toolbar.
2. Choose **One book** (as a **Web page** or **PDF**) or **A whole site**.
3. Pick the target book or site, optionally add a **Name**, private **Description**, **Tags**, **How many** individual links to generate (1–200), and a **Works until** expiration date.
4. Click **Make link** and copy the generated `https://<publisher>/v/<token>/` URL.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 3: The New link modal creates single or batch secret links for a book (Web page or PDF) or an entire site, with tags and optional expiry dates." -->
![Publisher New link modal](./img/05_new_link_modal.png)

Before copying links for external recipients, set the public domain under **Secret links → Change** (or call `links.address_set`) so every copied URL includes your public `https://` origin.
