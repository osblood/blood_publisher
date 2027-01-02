# Blood Publisher in short

Publisher puts books on the web and keeps them up to date. You choose the books for a **site**, who may read it, and how it looks. The same books can be on many sites, each with its own name, colours and words.

![From the source of a book to its reader](svg/parts.svg)

All of this works since 2 January 2027, unless a page says otherwise. The pictures of screens are drawings.

## The idea

- **A site is an address with books.** `https://publisher.twin.tf/ledger/` is the site `ledger`.
- **A brand changes what a site looks like and says.** The books themselves never change.
- **All settings are in one Foundry repository**, `publisher`. So they have versions, and two publishers can share them.
- **All that is made is in a temp space.** It is never in version control, it cleans itself, and it is made again when it is lost.
- **Books come from anywhere:** the code folder, git, Foundry, or a folder.
- **Every site is a drive.** You see what readers see, in the finder.

## The words

| Word | What it is |
|---|---|
| Book | A folder with a `booklet.toml` and pages in Markdown |
| Site | A page with chosen books, at its own address, with its own readers |
| Section | A heading on a site, with books under it |
| Brand | A folder with words, colours and pictures for a site |
| Source | A place where books come from |
| Secret link | An address for one person, that opens a book or a site without a login |
| Temp space | Where pages and PDFs are made and kept |
| Drive | A site as folders and files. In the contract: a vfs |

## What was decided

| Question | Decision |
|---|---|
| What do we call an entry like `/ledger/`? | A **site** |
| Where are settings, logins and brands? | In the Foundry repository `publisher` |
| And what was read? | In a file of its own on the Hero. It may be lost |
| What can a rebrand change? | Words, also with expressions, the HTML and CSS, the background picture, and single pages. For one site |
| Where does a rebrand begin? | With a default that comes with the app, or a copy of another brand |
| Where do books come from? | Foundry, the Forge, any git, or a local folder |
| Where are the pages that are made? | In a temp space, never in version control, and cleaned |

## Where to read on

| You want to know | Read |
|---|---|
| what you see and click | [The screens](02_screens/01_overview.md) |
| how a rebrand works | [Brands](03_brands/01_what_a_brand_is.md) |
| what is in Foundry, and how two publishers share it | [Settings in Foundry](04_settings_in_foundry/01_what_is_where.md) |
| where books come from, and where pages go | [Books](05_books/01_where_books_come_from.md) |
| how it works with the finder | [Drives](06_drives/01_a_drive_for_each_site.md) |
| what happens when something is wrong | [Problems](07_problems.md) |
| what is not done | [What is open](11_what_is_open.md) |
