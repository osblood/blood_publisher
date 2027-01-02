# Sources: where books come from

![The list of sources](../svg/screen_sources.svg)

Books in the repositories of your code folder are found by themselves. For books elsewhere, add a source.

1. Open the tab **Sources**, and click **New source**.
2. Choose **Git**, **Foundry** or **Folder**.
3. Give it a short name, and say where it is. For git you can give a branch, and for git and Foundry one folder.
4. Click **Save**. Its books are in **All books**, and you can put them on a site.

| Source | What you give | What Publisher does |
|---|---|---|
| The code folder | Nothing | Finds every book in a folder with `.collection_docs`. Fetches new versions from the Forge |
| Git | An address, and if you want a branch and a folder | Fetches the newest version, without its history, in the temp space |
| Foundry | The name of a repository, and if you want a folder | Copies what changed to the temp space |
| A folder | Its path | Reads it where it is |

A book of a source is called `@<source>/<folder>`, as in `@partner_books/manual`. A folder with a `booklet.toml` is a book, at most five folders deep.

## Rules

| What | Rule |
|---|---|
| Git | Only `https://`, `ssh://` and `git@`. So no address can start a command on the Hero |
| Our Forge | The token of the Hero is used, and never stands on a command line |
| A folder | Any folder that the service can read. So only who manages the Hero should add one |
| A source does not answer | It says why. What was there stays |
| A source is taken away | Its copy goes. A folder stays as it is |
