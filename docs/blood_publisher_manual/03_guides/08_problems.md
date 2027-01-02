# When something is wrong

Open the app Publisher. It opens on **Overview**, and there stands what needs you. The tab **Problems** has the whole list.

![The tab Problems](../svg/screen_problems.svg)

## Look one up

1. Open **Problems**. Type a part of the name of a book or a site, or a word of the message.
2. Click the problem. You see what was said, since when, how often, and which sites show that book.
3. Correct the cause: the page, the brand or the source.
4. Click **Make it again**. When all is well, the problem goes by itself.

![One problem: what was said, since when, and what to do](../svg/screen_problem.svg)

## What you can meet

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

An **error** means that a reader or you miss something. A **warning** means that it works, and is not as it should be.

## Good to know

- It looks at all sites, brands and sources every minute. **Look now** does not wait.
- **Also what is solved** shows what was wrong in the last 30 days.
- **Take it off the list** does not repair anything. When it is still so, it comes back.
- Wrong links in a book are found when it is made. To look through all books once: **Settings**, **Make all again**.

In a terminal, `hpub problems` gives the same list, and `hpub problems WORD` only what has that word. It ends with exit code 1 when there is an error.
