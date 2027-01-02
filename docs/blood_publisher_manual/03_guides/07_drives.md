# Drives: a site as files

![A site as a drive, and where each part comes from](../svg/drive.svg)

Each site is a drive, with its pages and PDFs as files. Use it to take all PDFs of a site at once, or to look at what readers get.

## Open it

| With | How |
|---|---|
| Your computer | Connect to the network drive of hero_router, and open `blood_publisher` |
| The finder | Every site stands under **Publisher**. The finder is not built yet |
| An app or agent | The methods of `vfs`: `vfs_list`, `dir_list`, `file_read` |

## Change a brand with files

![A site at the left, and its brand in Foundry at the right](../svg/screen_finder.svg)

The drive of a site is only to read. The repository `publisher` of Foundry is a drive too, and that one you can change. Put `background.jpg` or `logo.svg` in `brands/<name>/`, and the site has it a few seconds later.
