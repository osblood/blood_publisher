# blood_publisher

Finds the books in your repositories, makes them into web pages with `hdocs`, and serves them. An
open book follows its sources: build it again anywhere on this Hero and the page on your phone
loads the new version, where you were reading.

```sh
make run                        # build, install, start under hero_proc
hpub list                       # * published, ! older than its sources
cd ~/hero/code/my_repo/docs/my_manual
hpub publish .                  # make its page
hpub remove .                   # take its page away; the sources stay
hpub refresh                    # make those books again whose sources are newer
hpub pull                       # newer versions from the Forge, and refresh
hpub schedule 5                 # do that by itself every 5 minutes (so it starts); 0 is never
hpub sites                      # the pages with chosen books, and what is missing on them
hpub brands                     # other names and looks for a site; brand-new NAME makes one
hpub sources                    # books from git, Foundry or a folder; sync takes what is new
hpub temp                       # how big the temp space is; clean removes what nobody needs
```

`hpub --help` has all commands. The program is `hpub`, also in hero_proc; the service, its socket and its
data keep the name `blood_publisher`.

**`hdocs build` alone publishes nothing.** `hpub publish` does, and then the book is on the page `/`, for who may
read all books. `hpub remove` takes it away. A book that is published is made again when its sources are newer.

## What is a book

A folder with a `booklet.toml` in a collection: a folder with the marker `.collection_docs`, at
most three folders deep in a Git repository. A repository is a folder in the code folder, or one deeper:
`<repo>` or `<owner>/<repo>`. A collection may be inside another. The walk is made each time. Names that
start with `.` or `_` are skipped, and so are `target`, `node_modules` and `vendor`.

The one-file HTML ebook is made. A PDF is first made when a site that shows one is published (`site_publish`).
After that it is made each time the book is made, as long as a site or a link shows it.

A book that `hdocs` refuses keeps its last page, and `publication_get` says what is wrong with it, until the
service restarts. It is tried again when its sources change, and else once an hour.

A folder with a `ready.html` (and `ready.pdf`, when a site shows one) is a finished book, of which the
sources are elsewhere. It is shown as it is; `booklet.toml` then only has its `title` and `subtitle`.

Each page is compressed once, when it is made (`<page>.html.gz` beside it). A browser gets that copy,
so neither this service nor hero_proxy compresses for each reader.

Publishing never changes a source: it runs `hdocs build --keep-source`, so it needs an `hdocs` that
takes that option. The `hdocs` in Blood changes no source in any case.

## Sites: chosen books at one address

A site is a page at `/<name>/` with sections, and in each section the books you choose: as page, as
PDF, or both. It has its own title and its own logins, and the look of the OurWorld Venture books
(`server/sites_page.blood`, and the picture in `server/assets`; both are in the program).

| On the site | |
|---|---|
| `/<name>/` | the page |
| `/<name>/<book>/` | the book |
| `/<name>/<book>/<folder>.pdf` | its PDF, made each time the book is made |

### One look for all books of a site

Set `style_from` of a site to the id of a book (*Look like* in the app). The page of the site and all its books then take
the template of that book, its colours for light and dark, and its fonts. The books stay where they are and nothing in
their folders changes.

- The look is the template of that book, also one in its `templates/`, and the `<style>` in its `title/`.
- Those pages are made apart, in `~/hero/var/blood_publisher/temp/styled`. The same book keeps its own look on `/` and on other sites.
- They are made again when the book changes, and when the book with the look changes.
- A choice for light or dark counts for the page of the site and for every book on it.

It needs an `hdocs` that knows `--style-from`.

Make them in the app **Publisher** of the Navigator, or with the domain `sites`. The app is inside this
program (`services/blood_publisher/happs2/publisher`; `hpub --meta` shows it), and the Navigator gets it from there. The app also works from another Hero:

1. On the Hero of the publisher, give the router key of the other one access to the service `blood_publisher`
   (`access_grant_set` of hero_router, or its Remote page).
2. On your machine: open Publisher in the Navigator and choose that Hero.

A router with that access may do everything here: give it only to who manages the sites.

## Brands: the same books with another name

A brand is a folder `brands/<name>/` in the Foundry repository `publisher`: `brand.toml` with words to replace and parts to
leave out, `site.html`, `site.css`, `book.css`, a background, a logo, and pages of its own. A site has at most one.
The books are changed in a copy; their sources never. `hpub sites` says where a word is still left that may not be.

## Where everything is

| What | Where |
|---|---|
| Sites, links, logins (hashes), sources, brands | Foundry, the repository `publisher`. It can be synced to another publisher. Keep it closed |
| Who read what | `~/hero/var/blood_publisher/stats.sqlite`. May be lost |
| Pages, PDFs, copies of sources | `~/hero/var/blood_publisher/temp`. Made again when lost, removed when nobody needs it |

Each site is also a drive, only to read (domain `vfs`).

The books: `docs/blood_publisher_manual` for who uses it, `docs/blood_publisher_specs` for how it is meant. Their drawings are
made by `python3 docs/_draw/publisher.py`.

## Secret links

A link opens one book, or a whole site, without a login: `https://<publisher>/v/<token>/`. The token has 130 random
bits, so nobody can guess it. Who has the address can read, also when it is passed on.

- Make one or many at once in the app **Publisher** (*New link*), or with `link_make` of the domain `links`.
- A link may have a name, a description, tags, and a last day. They are only for you.
- Turn it off, let it end, or delete it: the address then answers "not found", as if it never was there.
- A link to a site shows all its books, and stays in its own address. The site keeps its login for everybody else.
- Say once at which address people reach this publisher (`address_set`, or *Change* in the app).

In a book that people read through a site or a link, every block of code has a *Copy* button: put an address or a
message in one, and the reader can copy it.

## Who read what

The pages of a site and of a link say how long they are read. *Who read what* in the app shows for a link, a site or
everything: views, different readers, time per chapter, time zone, device, and the site that brought them.

- A second counts when the page is in sight and there was a sign of life in the last minute.
- Not counted: this Hero and its admins on it, and programs such as those that make the preview in a chat.
- Of a PDF only the opening is known.
- Kept for 13 months, here and nowhere else: the address of a reader without its last part, the kind of device, the time
  zone. No cookie, and nothing on the device of the reader. Deleting a link deletes its views.
- A link with a name says who read. Tell people when the law where they live asks for it.

## New versions from the Forge

Every 5 minutes one question to the Forge says which repositories were pushed to. Of those with
published books it compares the newest commit, pulls when it differs, and makes the books again
whose sources changed. An open page then loads the new version. **A folder with changed files or commits
that are not on the Forge is left as it is**, and looked at again the next time; the log says so once. New files
that were never added to Git do not count: then it is pulled.

## Who may read all books

The page `/` has every book of this Hero. This Hero itself and its admins, always. Others:

| `lab secrets set BLOOD_PUBLISHER_LOGINS` | |
|---|---|
| not set | nobody through a door of a proxy |
| `ann:secret bob:other` | who has one of these logins (basic authentication) |
| `open` | everybody who reaches it |

It is read at the start: `hpub --restart` after a change.

`lab secrets set BLOOD_PUBLISHER_HIDDEN "hero_ old_"` leaves the repositories out of the page `/` whose names begin
like that. Their books stay published at their own addresses, on sites and in links. Also read at the start.

## On the web

The service has no port. [hero_proxy](https://forge.ourworld.tf/lhumina_code/hero_proxy) puts a name
and a certificate on it, on this machine or on another Hero. On the
machine of hero_proxy, as its admin:

```sh
# target: "blood_publisher", or "<hero>/blood_publisher" for one on another Hero
curl -s --unix-socket ~/hero/var/sockets/local/hero_proxy/rpc.sock http://x/api/proxy/rpc \
  -H 'Content-Type: application/json' -d '{"jsonrpc":"2.0","id":1,"method":"domain_add","params":{"params":
  {"domain":"books.example.com","target_type":"http_rpc","target":"blood_publisher"}}}'
```

## The contracts

| Domain | |
|---|---|
| `books` | find and list the books and their collections |
| `publish` | make, take away and refresh pages; pull the repositories; the schedule |
| `sites` | the pages with chosen books, and who may read them |
| `links` | secret links to a book or a site, and who read what |
| `brands` | brands and their files |
| `sources` | where books come from |
| `problems` | what went wrong: books that cannot be made, wrong links, sources that do not answer |
| `readers` | the rows of logins; only the service itself |
| `vfs` | each site as a drive |
| `http` | the web site itself, as a web server over binary RPC |

They are in `services/blood_publisher/oschemas`. Pages are in `~/hero/var/blood_publisher/temp/books`.

The web server over binary RPC is the library `webrpc` of `blood_lib`.

## Work on it

`make check` and `make happ-check` before a push. The screens are in `happs2`, for the Blood
Navigator; `make happ-check` checks them with `hnav --check`.

`make run && make test-integration` tests the running service with a small book of its own, which it takes
away again.
