# The schemas

The contract has nine domains. Each has its own folder in `services/blood_publisher/oschemas`:

| Domain | What it does |
|---|---|
| `books` | Which books there are |
| `publish` | Make, refresh and take away; the temp space |
| `sites` | Sites, what is missing, and logins |
| `links` | Secret links, and who read what |
| `brands` | Brands and their files |
| `sources` | Where books come from |
| `readers` | The rows of logins. Only for the service itself |
| `vfs` | The drives |
| `http` | The web pages, for a proxy |

!!oschemas path:../../services/blood_publisher/oschemas order:sites,brands,sources,publish,books,links,readers,vfs,http name:'The Schemas'
