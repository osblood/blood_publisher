# Settings in Foundry

![In Foundry, in the statistics, and in the temp space](../svg/what_is_where.svg)

The rule is simple: what you **choose** is in Foundry. What is **counted** is on this Hero. What is **made** is in the temp space.

## The repository `publisher`

```text
_osis/publisher/system/
  sites/site/<id>.otoml         a site, with its sections and books
  links/link/<id>.otoml         a secret link
  readers/reader/<id>.otoml     a login: name, salt and hash
  sources/source/<id>.otoml     a source of books
  publish/shown/<id>.otoml      a book that stands on the first page
brands/<name>/                  a brand
```

Publisher makes the repository when it is not there. Each row is a small text file, so Foundry shows what changed, when, and brings an older version back.

Publisher keeps a copy of the rows in SQLite to be fast. Foundry is what counts: a row that is changed there by hand is used here a few seconds later.

## Who may see this repository

It has the hash of every password, and every secret link. So it is **closed**, and must stay so: who can read it can open each link, and can try passwords on the hashes. Give it only to those who manage the sites.

Each hash has a salt of its own and is made with 20,000 rounds, so trying many passwords is slow. It does not save a password like `welcome1`.

## Not in Foundry

| What | Why |
|---|---|
| The web address of this publisher | Another publisher has another one |
| How often it looks for new versions | Belongs to the machine |
| Who read what | Much data, often written, and not needed elsewhere |

## Bring an older version back

Open the repository `publisher` in Foundry, choose the file, and take the version that you want. Publisher uses it a few seconds later. So a site that was deleted by mistake can come back, with its books and its links.

## Two publishers

![Two publishers with one set of settings](../svg/sync.svg)

Put the repository `publisher` on two Heroes, and let Foundry sync it. Then both have the same sites, brands, logins and links.

1. In Foundry on the first Hero, give the second one access to the repository `publisher`.
2. On the second Hero, take the repository with the sync of Foundry, **before** Publisher starts there for the first time.
3. Start Publisher there. It reads the settings and begins to make the pages.
4. Give it its own web address.

### What to know

- **Each needs the sources.** A site with a book from the code folder needs that repository on both. Books from git, or from Foundry on that Hero, are fetched by themselves.
- **No two rows get the same number.** Each new publisher takes a number of its own for the rows that it makes.
- **The same row changed on both at once:** Foundry keeps both versions in its history, and the last one is used.
- **Statistics are not added up.** Each counts its own readers.

This was designed for, and its parts are tested on one Hero. Two publishers on two Heroes were not tried yet.
