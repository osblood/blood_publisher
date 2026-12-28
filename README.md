# blood_publisher

Finds the books in your repositories, makes them into web pages with `hdocs`, and serves them. An
open book follows its sources: build it again anywhere on this Hero and the page on your phone
loads the new version, where you were reading.

```sh
make run                                  # build, install, start under hero_proc
blood_publisher list                      # * published, ! older than its sources
cd ~/hero/code/my_repo/docs/my_manual
blood_publisher publish .                 # make its page
hdocs build . --format ebook              # tells the publisher by itself (--no-publish: not)
blood_publisher pull                      # newer versions from the Forge, and make those books again
blood_publisher schedule 5                # do that by itself every 5 minutes (so it starts); 0 is never
blood_publisher sites                     # the pages with chosen books, and what is missing on them
```

## What is a book

A folder with a `booklet.toml` in a collection: a folder with the marker `.collection_docs`, at
most two folders deep in a Git repository of the code folder. A collection may be inside another. The walk is made each time. Names that
start with `.` or `_` are skipped. The one-file HTML ebook is made, and a PDF when a site shows one. A book that `hdocs`
refuses keeps its last page, and `publication_get` says what is wrong with it.

A folder with a `ready.html` (and `ready.pdf`, when a site shows one) is a finished book, of which the
sources are elsewhere. It is shown as it is; `booklet.toml` then only has its `title` and `subtitle`.

Each page is compressed once, when it is made (`<page>.html.gz` beside it). A browser gets that copy,
so neither this service nor hero_proxy compresses for each reader.

Publishing never changes a source: it runs `hdocs build --keep-source`, so it needs an `hdocs` that
has that option. A build by hand without it repairs names, links and headings in the book's folder.

## Sites: chosen books at one address

A site is a page at `/<name>/` with sections, and in each section the books you choose: as page, as
PDF, or both. It has its own title and its own logins, and the look of the OurWorld Venture books
(`server/sites_page.blood`, and the picture in `server/assets`; both are in the program).

| On the site | |
|---|---|
| `/<name>/` | the page |
| `/<name>/<book>/` | the book |
| `/<name>/<book>/<folder>.pdf` | its PDF, made each time the book is made |

Make them in the app **Publisher** of the Navigator, or with the domain `sites`. The app is inside this
program (`services/blood_publisher/happs/publisher`; `blood_publisher --meta` shows it), and the Navigator gets it from there. The app also works from another Hero:

1. On the Hero of the publisher, give the router key of the other one access to the service `blood_publisher`
   (`access_grant_set` of hero_router, or its Remote page).
2. On your machine: open Publisher in the Navigator and choose that Hero. A Navigator from before
   28 December 2026 does not find it by itself: `make happ-install` in this repo.

A router with that access may do everything here: give it only to who manages the sites.

## New versions from the Forge

Every 5 minutes one question to the Forge says which repositories were pushed to. Of those with
published books it compares the newest commit, pulls when it differs, and makes the books again
whose sources changed. An open page then loads the new version. **A folder with changes or commits
that are not on the Forge is left as it is**, and looked at again the next time; the log says so.

## Who may read all books

The page `/` has every book of this Hero. This Hero itself and its admins, always. Others:

| `lab secrets set BLOOD_PUBLISHER_LOGINS` | |
|---|---|
| not set | nobody through a door of a proxy |
| `ann:secret bob:other` | who has one of these logins (basic authentication) |
| `open` | everybody who reaches it |

It is read at the start: `blood_publisher --restart` after a change.

## On the web

The service has no port. [hero_proxy](https://forge.ourworld.tf/lhumina_code/hero_proxy) puts a name
and a certificate on it, on this machine or on another Hero:

```sh
hero_proxy_rpc domain_add '{"params":{"domain":"books.example.com","target_type":"http_rpc",
  "target":"blood_publisher","https_redirect":true}}'      # or "<hero>/blood_publisher"
```

## The contracts

| Domain | |
|---|---|
| `books` | find and list the books and their collections |
| `publish` | make, take away and refresh pages; pull the repositories; the schedule |
| `sites` | the pages with chosen books, and who may read them |
| `http` | the web site itself, as a web server over binary RPC |

They are in `services/blood_publisher/oschemas`. Pages are in `~/hero/var/blood_publisher/books`.

The web server over binary RPC is the library `webrpc` of `blood_lib`.

## Work on it

`make check` and `make happ-check` before a push; `make run && make test-integration` tests the running service with a small
book of its own, which it takes away again.
