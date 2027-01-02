# What is where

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
