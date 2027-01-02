# Problems

Before, a book that could not be made was only in the log. A reader saw an old page, and nobody knew. Now every problem is kept, with its reason, until it is solved.

## What is found

| Kind | What is wrong | Level |
|---|---|---|
| Book not made | The document generator refuses it. Readers keep the last good page | Error |
| Link or picture | The book is made, and a link leads nowhere or a picture is not there | Warning |
| Site | A book or a brand is gone | Error |
| Site | A word is left that the brand does not allow, or the picture of a card is not there | Warning |
| Brand | A line in `brand.toml` has a mistake. That line does nothing | Warning |
| Source | It cannot be fetched. What was fetched before stays in use | Error |
| Repository | It has a newer version, and its folder has work that is not on the Forge | Warning |
| Forge, Foundry | It does not answer, so nothing new comes in | Error |
| Publisher | Something in Publisher itself failed | Error |

## When it is found, and when it is solved

- **While it works.** A book that fails is a problem at once. When it is made well, the problem is solved at once.
- **By looking.** Every minute it looks at all sites, brands and sources. What is right again is solved.
- A book that nobody is shown any more is no problem any more.
- When a call to Publisher itself failed, nobody can say later that it is well. A day without the same failure counts as solved.

## What is kept

The same thing again is one row, with a number: since when, last seen, how often. What is solved stays for 30 days, to look back. You can take a problem off the list; when it is still so, it comes back.

Problems are kept on this Hero, beside the statistics. They are not in Foundry: another publisher has its own.

The domain `problems` has the calls: see [The schemas](12_schemas.md).
