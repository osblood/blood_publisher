# Curated Sites and Access Control

A **Site** is a branded, multi-section portal served at `/<name>/` that presents only the books you choose — as web pages, PDFs, or both — with independent access control separate from the full `/` catalog.

## Site Routes and Structure

Every enabled site exposes a clean, predictable URL tree:

| Route | What It Serves |
|---|---|
| `/<name>/` | The site's landing page with titled sections, book cards, descriptions, and optional cover pictures. |
| `/<name>/<book_path>/` | The reader edition of the book (single-file HTML ebook with `Copy` buttons on code blocks and live-reload SSE). |
| `/<name>/<book_path>/<folder>.pdf` | The book's generated PDF (served when the book's `form` is `both` or `pdf`). |
| `/<name>/<book_path>/_picture` | The book card's cover image (`intro.svg` by default if present, or a custom image in the book folder, served with a sandboxed CSP). |
| `/<name>/_events` | SSE update stream emitting `*` whenever a book changes so open site pages reload without leaking book IDs from other sites. |

## Configuring a Site in the Site Editor

Click any row on the **Sites** tab (or create a site with **New site**) to open the **Site editor**.

![One site, with its page, its brand, its books and its readers](../svg/screen_site.svg)

Inside the Site editor you can:

1. **Set identity and availability (`The page`):**
   - **Title:** Displayed at the top of the landing page and in HTTP Basic Auth prompts.
   - **Address:** URL slug (`a–z`, `0–9`, `_`, `-`; cannot be `v`, which is reserved for secret links).
   - **On: readers can open it:** When switched off, external visitors receive HTTP `404 Not Found` (local Hero admins can still preview).
   - **Everybody may read, without a login:** When switched off, visitors must authenticate with one of the site's logins (or open the site through a secret link).
2. **Organize sections and books:**
   - Add named sections (for example `Core Manuals`, `Onboarding`, `Specifications`).
   - Click **Add book** inside a section to pick any discovered book, override its URL slug (`path`), display `title`, subtitle (`line`), cover `picture` (`svg`, `png`, `jpg`, or `webp`), and delivery format (**Page and PDF**, **Page only**, or **PDF only**).
   - Reorder books with **Up**, edit with **Change**, or remove entries without affecting the underlying book sources.
3. **Save and build:**
   - Clicking **Save** persists the site definition (`sites.site_set`) and automatically calls `sites.site_publish`, queuing `hdocs` builds for any missing or stale HTML/PDF files.

## Another Name, or Another Look

For other words, colours and pictures, give the site a brand: see [Brands](04_brands.md). To only take the colours of another book, use **Look like**, as below. A site has one of the two.

## One Look for All Books of a Site

A site can show all its books in the look of one other book. Set **Look like** in the site editor (`style_from` in the API) to the id of that book, such as `blood_home/docs/hero_blood_manual`.

| What | Comes from |
|---|---|
| Text, pictures and order of the pages | each book itself |
| Template of the PDF, colours and style sheet of the pages | the chosen book |
| Page of the site, with its Light/Dark button | the chosen book |

- The books are made a second time, in `~/hero/var/blood_publisher/temp/styled/`. Their own pages, and other sites with the same books, stay as they are.
- When the chosen book changes, all books of the site are made again.
- The reader's choice of light or dark holds for the site and all its books.
- Leave the field empty and every book has its own look again.

`hdocs build <book> --style-from <other book>` does the same for one book on the command line.

## Checking Site Completeness

Before sharing a site, verify that every referenced book, HTML page, PDF, and cover picture exists. Publisher displays a warning banner directly in the Site editor when anything is missing, and you can also inspect all sites from the terminal:

```sh
hpub sites
```

Possible `site_check` findings:

| Finding | Cause & Fix |
|---|---|
| `no such book` | The book is no longer in the code folder, or in its source. Update or remove the entry in the Site editor. |
| `html not made` | The book's HTML ebook has not been built yet. Save the site or run `hpub publish <book>`. |
| `pdf not made` | The book requires a PDF (`both` or `pdf`) that is still building or failed. Check `publication_get` and re-save the site. |
| `no such picture` | The custom `picture` filename configured on the book card does not exist in the book's folder. |
| `no such brand` | The brand of the site is gone. Choose another one, or bring it back in Foundry. |
| `still says <word>: <page>` | A word that the brand does not allow is still in that page. Add a rule to the brand. |

## Access Control: Sites vs. Root Index (`/`)

Blood Publisher separates access for curated sites from access to the full `/` catalog of every book on your Hero:

### Per-Site Reader Logins

- Managed under **Readers** in the Site editor, or via `sites.site_login_set`, `sites.site_login_delete`, and `sites.site_login_list`.
- Usernames cannot be blank or contain `:`, tabs, or newlines.
- Only a hash of each password is kept, in the repository `publisher` of Foundry, and it can never be read back — set a new password to reset access.
- Deleting a site automatically deletes its logins.

### Root Catalog (`/`) Access via `BLOOD_PUBLISHER_LOGINS`

Your local Hero and its admins always have access to `/`. External visitors arriving through `hero_proxy` are governed by the secret `BLOOD_PUBLISHER_LOGINS`, read once at startup:

| `BLOOD_PUBLISHER_LOGINS` Value | Who Can Read `/` Through a Proxy |
|---|---|
| *(unset or empty)* | Nobody through a proxy door (`403 Forbidden`). |
| `ann:secret bob:other` | Visitors authenticating via HTTP Basic Auth with any space-separated `user:password` pair. |
| `open` | Everyone who can reach the proxy domain. |

Apply changes by updating the secret and restarting `hpub`:

```sh
lab secrets set BLOOD_PUBLISHER_LOGINS "ann:strongpass bob:anotherpass"
hpub --restart
```

### Leaving repositories out of `/`

`/` has one section per repository. To leave some out, say how their names begin, with spaces between:

```sh
lab secrets set BLOOD_PUBLISHER_HIDDEN "hero_"
hpub --restart
```

Their books stay published: the pages keep their addresses, and sites and links that use them keep working. `hpub list`
and the app still show them.
