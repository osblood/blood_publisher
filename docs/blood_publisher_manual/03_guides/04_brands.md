# Brands: another name and look

![The same books, without a brand and in one](../svg/rebrand.svg)

A brand gives a site other words, colours and pictures. The books stay as they are, so you correct a mistake once, and it is right on every site.

## Make one in five minutes

1. Open **Publisher**, the tab **Brands**, and click **New brand**. Call it `partner_x`. It begins as the one that comes with the app.
2. Click `brand.toml` and write the title and the words:

   ```toml
   title = "Partner X"
   line  = "Your own cloud, in your own building"

   [[replace]]
   find = "OurWorld Venture"
   with = "Partner X"
   ```

3. Try a sentence under **Try the words**, and click **Save**.
4. Open your site, choose the brand, and click **Save**. Every book is made again, in the brand.
5. Look at the top of the site. Does it say `still says OurWorld Venture`, then that page still has the old name.

![One brand in the app](../svg/screen_brand.svg)

## What is in it

![What a brand has, and where it shows](../svg/brand_parts.svg)

Change the colours at the top of `site.css`. For another picture, logo or page, put the file in the folder of the brand in Foundry: see [Drives](07_drives.md).

## All rules for words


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

## How it works

![Six steps, in a copy](../svg/dress.svg)

## When something is not right

| You see | Do this |
|---|---|
| The old name is still in a drawing | The drawing splits it over two lines. Add a rule for each part, or put your own drawing in `pages/<book>/` |
| A word inside another word changed too | You have `whole = false`, or an expression without `\b` at its ends |
| A book says that it is only a finished PDF | A brand cannot change it. Choose **Page only** for that book |
| You want the old one back | Foundry has all versions of every file |
