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
blood_publisher schedule 10               # refresh what changed, every 10 minutes; 0 is never
```

## What is a book

A folder with a `booklet.toml` in a collection: a folder with the marker `.collection_docs`, at
most two folders deep in a Git repository of the code folder. The walk is made each time. Names that
start with `.` or `_` are skipped. Only the one-file HTML ebook is made. A book that `hdocs`
refuses keeps its last page, and `publication_get` says what is wrong with it.

Publishing never changes a source: it runs `hdocs build --keep-source`, so it needs an `hdocs` that
has that option. A build by hand without it repairs names, links and headings in the book's folder.

## Who may read

This Hero itself and its admins, always. Others:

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
| `publish` | make, take away and refresh pages; the schedule |
| `http` | the web site itself, as a web server over binary RPC |

They are in `services/blood_publisher/oschemas`. Pages are in `~/hero/var/blood_publisher/books`.

## The library: a web server over binary RPC

`lib/webrpc` serves `http` for any Blood service. The service says which folders it shows, or answers
itself; the library does paths, listings, etags, multipart forms, bodies in parts of 1 MiB, live
events and basic authentication.

```blood
webrpc.files([webrpc.Mount { at: "/", folder: "/srv/site", listing: true }], ask)
```

Paths that leave the folder and hidden files are never served. `webrpc.through_a_door(ask)` tells a
visitor of a proxy from the Hero itself. There are no byte ranges and no WebSockets.

## Work on it

`make check` before a push; `make run && make test-integration` tests the running service with a small
book of its own, which it takes away again.
