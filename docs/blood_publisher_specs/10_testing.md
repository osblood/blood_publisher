# Testing

| What | How | How long |
|---|---|---|
| The rules: words, leaving out, addresses of sources, templates, problems | 75 unit tests, `make check` | 10 s |
| Brands, sources, drives, Foundry, problems and cleaning | `integration_test/brands.sh`, on the real service, with a book from a folder and one from Foundry | 9 s |
| Books, sites, links, logins, restart | `integration_test/run.sh`, on the real service | 8 s |
| The screens against the contract | `make happ-check` | 1 s |

Git over the network was tried by hand, with a public repository of our Forge: fetched, found and made in a few seconds.

Tests use the services that run on the Hero. What they make has a name with `test_`, and they take it away again.

Some things that the tests prove:

- A brand does not change one byte of the source.
- A visitor cannot get the rules of a brand, or a file outside it.
- An address for git cannot start a command.
- A page that is lost is made again, and one that nobody needs is removed.
- A change in a repository of Foundry reaches the book.
- A login that is set is in Foundry, and goes when its site is deleted.
- A book that breaks is a problem with its reason, and is solved by itself when the book is right again.
- A wrong link is a warning that says which link.
