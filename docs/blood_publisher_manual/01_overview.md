# Overview and Capabilities

**`hpub` puts your books on the web, and keeps them up to date by itself.** You write in a folder of your repository. It finds the book, has it made, and shows it to the people you choose: everybody, people with a login, or the one person who has a secret link.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hpub` is one of them.

## Why we made it

You send somebody a PDF. A week later you correct a page, and that person still reads the old one. So you send it again, and a third time. After a month nobody knows which one is right.

A web site solves that, but then somebody has to make the pages, copy them to a server, and do so after each change. And not every reader may see everything: a manual is for all, a proposal is for three people. `hpub` does this work. You write and save, and the page follows.

## What it does

```bash
hpub list             # your books. * is published, ! is older than its sources
hpub publish .        # the book in this folder
hpub schedule 5       # look for new versions every five minutes
```

| You can | How |
|---|---|
| publish a book as a web page, and as a PDF | it finds each book in your repositories by itself |
| leave it alone | it asks the Forge for new versions, and makes a book again when its text changed |
| make a **site**: chosen books on one page | with its own address, its own readers, and one look for all its books |
| **rebrand** a site | other words, colours and pictures, without a change in the books |
| take books from elsewhere | git, Foundry, or a folder |
| keep all settings safe, and share them | they are in a repository of Foundry |
| open a site as a **drive** | with its pages and PDFs as files |
| send a **secret link** to one book or one site | without a login, with a last day when you want that, for up to 200 people at once |
| see what was read | views, readers, and time for each chapter |

Blood Publisher ships its native desktop interface (`services/blood_publisher/happs2/publisher`) embedded inside the `hpub` binary. Hero Navigator (`hnav`) loads the app directly from the running service, whether the publisher runs on your local machine or on a remote Hero granted access via `hero_router`.

![The list of sites in the app Publisher](svg/screen_sites.svg)

This is the app **Publisher**. It is inside `hpub`, and opens in the Navigator, also for an `hpub` on another machine that lets you in.

## How it fits together

![From the source of a book to its reader](svg/parts.svg)

1. `hpub` looks through your repositories for books: folders with a `booklet.toml`. Every five minutes it asks the Forge, our server for Git, whether there is something newer.
2. [`hdocs`](https://bloodos.twin.tf/apps/hdocs/) makes the page and the PDF. It changes nothing in your folder.
3. `hpub` keeps the finished pages in a temp space, and makes them again when they are lost. Sites, links, logins and brands are in the repository `publisher` of Foundry. What was read is in a file of its own.
4. It has no port of its own. A proxy, [`hproxy`](https://bloodos.twin.tf/apps/hproxy/) or `hero_proxy`, gives it a web address and a certificate, on the same machine or on another one.
5. `hproc` keeps it running, and `hrouter` says who may manage it.

More in [Architecture](04_architecture.md).

## What makes it different

- **An open page follows its source.** When the book changes, the page loads the new version, at the chapter where the reader was.
- **A mistake does not break the site.** When a book cannot be made, the last good page stays.
- **Your work stays yours.** It changes no source, and a repository with open changes is not touched when new versions are fetched.
- **It counts readers without following them.** No cookie, and nothing on the device of the reader. What it keeps stays on your machine, for 13 months at most.
- **A link that is switched off looks as if it never was there.** A link has 130 random bits, so nobody can guess it. But who has it can pass it on.

It shows books, and no more. For a shop, a blog with comments, or pages that people change in the browser, use a system for web sites.

## How far it is

- **It works, and is in use:** [our manuals](https://publisher.twin.tf/osblood/) come from it.
- **In the code folder, only our Forge:** there it fetches new versions from `forge.ourworld.tf`. Add another git repository as a source, and it is fetched too.
- **Of a PDF it only knows that it was opened**, and not how long it was read.
- **Not measured:** how many people can read at the same time.

## Where to go

| You want to | Read |
|---|---|
| publish your first book | [Getting started](02_getting_started.md) |
| know how books are found, made and kept up to date | [Books and publishing](03_guides/01_books_and_publishing.md) |
| make a site, and choose who may read it | [Curated sites](03_guides/02_curated_sites.md) |
| give a site another name and look | [Brands](03_guides/04_brands.md) |
| use books from git, Foundry or a folder | [Sources](03_guides/05_sources.md) |
| keep the settings safe, or run two publishers | [Settings in Foundry](03_guides/06_settings_in_foundry.md) |
| see a site as files | [Drives](03_guides/07_drives.md) |
| find out why a book is not there | [When something is wrong](03_guides/08_problems.md) |
| know where pages are kept, and when they go | [The temp space](03_guides/09_the_temp_space.md) |
| send a secret link, or see what was read | [Secret links and analytics](03_guides/03_secret_links_and_analytics.md) |
| put it on a web address, or look up a command | [CLI and operations](05_cli_and_operations.md) |
| know how it is made | [Architecture](04_architecture.md) |
| call it from your own program | the last chapter, with all schemas |
