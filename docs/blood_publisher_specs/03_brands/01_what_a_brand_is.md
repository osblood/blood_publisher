# What a brand is

![The same books, without a brand and in one](../svg/rebrand.svg)

Another company sells the same product, with its own name. You do not want a second copy of all books: then you correct every mistake twice. A brand solves that. It is a small folder with what is different, and a site uses it.

![What a brand has, and where it shows](../svg/brand_parts.svg)

| File | What it does | Must it be there? |
|---|---|---|
| `brand.toml` | Title, words, and what is left out | Yes |
| `site.html` | How the page is built | No. Then that of the app |
| `site.css` | Its colours and sizes | Only when `site.html` asks for it |
| `background.jpg` | The picture behind the page | Only when `site.css` asks for it |
| `logo.svg`, `.png` or `.webp` | Above the title | No |
| `book.css` | The colours of every book | No |
| `template.toml` | A template of `hdocs`, for books and PDFs | No |
| `pages/<book>/…` | In place of a file of that book, or an extra page | No |

One brand can be used by many sites. One site has at most one brand.

## The page

`site.html` is normal HTML with four places that Publisher fills in:

| Place | Becomes |
|---|---|
| `{{title}}` | The title of the brand, or else that of the site |
| `{{line}}` | The line under the title |
| `{{logo}}` | The logo, when there is one |
| `{{sections}}` | All sections with their books |

Visitors can get the style sheets, pictures and fonts of a brand, at `_brand/` of the site. They cannot get its rules, its templates or its pages.
