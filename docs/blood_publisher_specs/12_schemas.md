# The schemas

The contract has ten domains. Each has its own folder in `services/blood_publisher/oschemas`:

| Domain | What it does |
|---|---|
| `books` | Which books there are |
| `publish` | Make, refresh and take away; the temp space |
| `sites` | Sites, what is missing, and logins |
| `links` | Secret links, and who read what |
| `brands` | Brands and their files |
| `sources` | Where books come from |
| `problems` | What went wrong, and trying it again |
| `readers` | The rows of logins. Only for the service itself |
| `vfs` | The drives |
| `http` | The web pages, for a proxy |

!!oschemas path:../../services/blood_publisher/oschemas order:sites,brands,sources,publish,books,links,problems,readers,vfs,http name:'The Schemas'
