# Other words

The words are in `brand.toml`:

```toml
title = "Partner X"
line  = "Your own cloud, in your own building"
never = ["OurWorld"]

[[replace]]
find = "OurWorld Venture"
with = "Partner X"

[[replace]]
match = "(?i)our\\s*world"
with  = "Partner X"
files = ["*.md", "*.svg"]

[[leave_out]]
heading = "Sold Through*"
books   = ["*product_strategy*"]

[[leave_out]]
page = "*the_local_channel.md"
```

## Replace

| Setting | Means |
|---|---|
| `find` | Plain words. Only whole words: `Hero` is not in `Heroes`. Also when the line ends between two of them |
| `match` | An expression, in place of `find`. `$1` in `with` is its first group |
| `with` | What comes in its place. Empty takes it away |
| `any_case` | `true`: also `OURWORLD`, which then becomes `PARTNER X` |
| `whole` | `false`: also inside other words |
| `files` | Only in these files. `*` is any text |
| `books` | Only in these books |

The rules go from top to bottom, each on what the one before made. So put the longest name first.

![Where words are replaced, and where not](../svg/words.svg)

## Leave out

`heading` takes away a heading and all below it, up to the next heading of the same level. `page` takes away a page. Both together: that heading, only on that page.

## What may not be left

After all rules, Publisher looks for the words in `never`. Is one still there, then the site says so, with the page. Without `never`, it looks for each `find` that is for all books and files.

This is the check before you send the site to anyone. It reads text, and not the pixels of a photo.
