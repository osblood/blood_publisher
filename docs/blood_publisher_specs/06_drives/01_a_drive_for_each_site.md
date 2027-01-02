# A drive for each site

![A site as a drive](../svg/drive.svg)

Publisher has the contract `vfs`, the one interface for files that all our services use. Each site is one drive. hero_router offers them as a network drive too, so any computer can open them.

| What | Rule |
|---|---|
| Can it be changed? | No. Every method that writes says that these files are only to read |
| Which sites are there? | All, also those that are off, with their books as they are made now |
| Who may? | An admin of the Hero, and who was given access to Publisher. Not a visitor, and not who has a login for the site |
| A file changes while you read it | The next piece is refused, and the reader begins again. So nobody gets half an old file and half a new one |
