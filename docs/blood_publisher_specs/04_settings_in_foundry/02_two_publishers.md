# Two publishers

![Two publishers with one set of settings](../svg/sync.svg)

Put the repository `publisher` on two Heroes, and let Foundry sync it. Then both have the same sites, brands, logins and links.

1. In Foundry on the first Hero, give the second one access to the repository `publisher`.
2. On the second Hero, take the repository with the sync of Foundry, **before** Publisher starts there for the first time.
3. Start Publisher there. It reads the settings and begins to make the pages.
4. Give it its own web address.

## What to know

- **Each needs the sources.** A site with a book from the code folder needs that repository on both. Books from git, or from Foundry on that Hero, are fetched by themselves.
- **No two rows get the same number.** Each new publisher takes a number of its own for the rows that it makes.
- **The same row changed on both at once:** Foundry keeps both versions in its history, and the last one is used.
- **Statistics are not added up.** Each counts its own readers.

This was designed for, and its parts are tested on one Hero. Two publishers on two Heroes were not tried yet: see [What is open](../10_what_is_open.md).
