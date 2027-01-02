#!/usr/bin/env bash
# Brands, sources, the temp space and the drives, with the real Foundry. First: make run.
# It writes one small book in this repository and one brand in Foundry, and takes both away again.
set -euo pipefail
cd "$(dirname "$0")/.."
name=blood_publisher
bin=${PATH_BIN:-$HOME/hero/bin}/hpub
temp=${PATH_VAR:-$HOME/hero/var}/$name/temp
book=$PWD/docs/test_brand_book
site= source= second=
fail() { echo "WRONG: $*" >&2; exit 1; }
call() { # call METHOD PARAMS DOMAIN [SERVICE]
    curl -s -m 20 --unix-socket "${PATH_SOCKETS:-$HOME/hero/var/sockets}/local/hero_router/rpc.sock" -H 'content-type: application/json' \
        -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$1\",\"params\":$2}" "http://local/local/${4:-$name}/api/$3/rpc"
}
has() { local got; got=$(cat); case $got in *"$1"*) ;; *) echo "answer: ${got:0:600}" >&2; return 1 ;; esac; }
page() { "$bin" fetch "$1" 2>/dev/null; }
until_has() { for _ in $(seq 150); do page "$1" | grep -F -- "$2" >/dev/null && return; sleep 0.1; done; return 1; }
clean() {
    [ -z "$site" ] || call site_delete "{\"sid\":\"$site\"}" sites >/dev/null || true
    [ -z "$source" ] || call source_delete "{\"sid\":\"$source\"}" sources >/dev/null || true
    [ -z "$second" ] || call source_delete "{\"sid\":\"$second\"}" sources >/dev/null || true
    call repo_delete_directory '{"req":{"repo_name":"publisher","path":"test_books","branch":""}}' repo blood_foundry >/dev/null || true
    call brand_delete '{"name":"test_brand"}' brands >/dev/null || true
    rm -rf "$book"
    "$bin" clean >/dev/null || true
}
[ ! -e "$book" ] || fail "$book is there already"
trap clean EXIT

mkdir -p "$book/images"
printf 'title = "test_ Oldname book"\nsubtitle = "By Oldname"\n' > "$book/booklet.toml"
printf '# Oldname\n\nOldname costs 10 EUR. ![Oldname](images/Oldname.svg)\n\n## Secret\n\nhidden words\n\n## Open\n\nshown words\n' > "$book/01_one.md"
printf '# Inside\n\nonly for us\n' > "$book/02_inside.md"
printf '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 90 20"><text x="1" y="15">Oldname</text></svg>\n' > "$book/images/Oldname.svg"
before=$(cd "$book" && find . -type f -exec sha1sum {} + | sort)

# A source: the folder, by a name of its own.
source=$(call source_set "{\"data\":{\"name\":\"test_source\",\"kind\":\"folder\",\"at\":\"$book\",\"enabled\":true}}" sources | sed -n 's/.*"result":"\([^"]*\)".*/\1/p')
[ -n "$source" ] || fail "the source is not made"
call source_sync '{"name":"test_source"}' sources | has '"books":1' || fail "the source has no book"
call source_sync '{"name":"test_none"}' sources | has '"code":-32000' || fail "a source that is not there can be synced"
call source_set '{"data":{"name":"test_bad","kind":"git","at":"ext::sh -c id","enabled":true}}' sources | has '"error"' || fail "git may start a program"
call source_set '{"data":{"name":"test_bad","kind":"folder","at":"../x","enabled":true}}' sources | has '"error"' || fail "a source is a folder that is not whole"
id=@test_source

# A brand, and what it does to a sentence.
call brand_new '{"req":{"name":"test_brand","from":""}}' brands | has '"site.html"' || fail "the brand has not its files"
call brand_new '{"req":{"name":"test_brand","from":""}}' brands | has '"error"' || fail "a brand is made twice"
rules='title = \"test_ Partner\"\nline = \"a line\"\n[[replace]]\nfind = \"Oldname\"\nwith = \"Newname\"\n[[replace]]\nmatch = \"([0-9]+) EUR\"\nwith = \"$1 euro\"\n[[leave_out]]\nheading = \"Secret\"\n[[leave_out]]\npage = \"02_*\"\n'
set_file() { call brand_file_set "{\"file\":{\"brand\":\"test_brand\",\"path\":\"$1\",\"text\":\"$2\"}}" brands; }
set_file brand.toml "$rules" | has '"faults":[]' || fail "the rules are not taken"
set_file brand.toml '[[replace]]\nfind = \"a\"\n' | has '"error"' || fail "rules with a mistake are kept"
call brand_text_get '{"req":{"brand":"test_brand","path":"brand.toml"}}' brands | has '[[leave_out]]' || fail "the rules cannot be read"
call brand_text_get '{"req":{"brand":"test_brand","path":"background.jpg"}}' brands | has '"error"' || fail "a picture is given as text"
set_file ../x.toml 'a' | has '"error"' || fail "a file outside the brand is written"
set_file book.css ':root{--test-brand:one}' >/dev/null
call brand_try '{"req":{"brand":"test_brand","book":"","text":"Oldname for 5 EUR"}}' brands | has 'Newname for 5 euro' || fail "the words are not changed"

# The site in that brand.
one() { printf '{"data":{%s"name":"test_brand_site","title":"test_ Oldname site","enabled":true,"open":true,"brand":"%s","sections":[{"title":"Oldname books","books":[{"book":"%s","form":"both","path":"a_book"}]}]}}' "$1" "$2" "$id"; }
call site_set "$(one "" test_brand | sed 's/"sections"/"style_from":"a\/b","sections"/')" sites | has '"error"' || fail "a site has a brand and a style"
site=$(call site_set "$(one "" test_brand)" sites | sed -n 's/.*"result":"\([^"]*\)".*/\1/p')
[ -n "$site" ] || fail "the site is not made"
call site_publish '{"site_name":"test_brand_site"}' sites | has '"result":' || fail "the site does not make its book"
until_has /test_brand_site/a_book/ "Newname costs 10 euro" || fail "the book is not in the brand: $(call site_check '{"site_name":"test_brand_site"}' sites) $(call publication_get "{\"book\":\"$id|#test_brand\"}" publish)"
got=$(page /test_brand_site/a_book/)
for no in "hidden words" "only for us" ">Oldname<"; do case $got in *"$no"*) fail "the book still has: $no" ;; esac; done
for yes in "shown words" "--test-brand:one"; do case $got in *"$yes"*) ;; *) fail "the book has not: $yes" ;; esac; done
page /test_brand_site/ | grep -F 'test_ Partner' >/dev/null || fail "the page has not the title of the brand"
page /test_brand_site/ | grep -F 'Newname books' >/dev/null || fail "a section has the old words"
page /test_brand_site/ | grep -F 'Oldname' && fail "the page still says the old name"
page /test_brand_site/_brand/site.css | grep -F -- '--space' >/dev/null || fail "the style of the page is not served"
for bad in brand.toml site.html ../brand.toml pages/x.svg; do page "/test_brand_site/_brand/$bad" >/dev/null && fail "a visitor gets $bad"; done
[ "$before" = "$(cd "$book" && find . -type f -exec sha1sum {} + | sort)" ] || fail "the brand changed the sources"
for _ in $(seq 100); do call site_check '{"site_name":"test_brand_site"}' sites | grep -qF '"result":[]' && break; sleep 0.1; done
call site_check '{"site_name":"test_brand_site"}' sites | has '"result":[]' || fail "the site is not complete"
page /test_brand_site/a_book/test_source.pdf | head -c 5 | grep -q '%PDF-' || fail "there is no PDF in the brand"

# A change of the brand in Foundry itself reaches the site, and what is left is told.
call file_list '{}' vfs blood_foundry >/dev/null || true
set_file brand.toml "never = [\\\"costs\\\"]\\n$(printf '%s' "$rules" | sed 's/Newname/Thirdname/')" >/dev/null
until_has /test_brand_site/a_book/ "Thirdname costs" || fail "a change of the brand does not reach the book"
for _ in $(seq 50); do call site_check '{"site_name":"test_brand_site"}' sites | grep -qF 'still says costs' && break; sleep 0.1; done
call site_check '{"site_name":"test_brand_site"}' sites | has 'still says costs: 01_one.md' || fail "a word that may not be left is not told"
call brand_delete '{"name":"test_brand"}' brands | has 'test_brand_site' || fail "a brand in use is deleted"

# The site as a drive.
list() { call dir_list "{\"req\":{\"vfs\":\"test_brand_site\",\"path\":\"$1\"}}" vfs; }
list "" | has '"name":"site.toml"' || fail "the drive has no site.toml"
list "brand" | has '"name":"brand.toml"' || fail "the drive has not the brand"
list "books/a_book" | has '.pdf"' || fail "the drive has not the PDF"
list "nothing" | has '"code":-32000' || fail "a folder that is not there is listed"
tag=$(call entry_get '{"req":{"vfs":"test_brand_site","path":"site.toml"}}' vfs | sed -n 's/.*"etag":"\([^"]*\)".*/\1/p')
call file_read "{\"req\":{\"vfs\":\"test_brand_site\",\"path\":\"site.toml\",\"etag\":\"$tag\",\"offset\":0,\"size\":9000}}" vfs | has '"result":[110,97,109,101,' || fail "site.toml cannot be read"
call file_read '{"req":{"vfs":"test_brand_site","path":"site.toml","etag":"old","offset":0,"size":9}}' vfs | has '"code":-32002' || fail "another version is read"
call dir_create '{"req":{"vfs":"test_brand_site","path":"x"}}' vfs | has '"error"' || fail "the drive can be written"

# A source in Foundry: one folder of a repository, with a book in it. What changes there comes along.
put() { call repo_write_file "{\"req\":{\"repo_name\":\"publisher\",\"path\":\"test_books/one/$1\",\"content\":\"$2\",\"branch\":\"\",\"encoding\":\"utf-8\"}}" repo blood_foundry; }
put booklet.toml 'title = \"test_ in Foundry\"\n' | has '"result"' || fail "Foundry takes no file"
put 01_one.md '# One\n\nfrom Foundry\n' >/dev/null
second=$(call source_set '{"data":{"name":"test_foundry","kind":"foundry","at":"publisher","path":"test_books","enabled":true}}' sources | sed -n 's/.*"result":"\([^"]*\)".*/\1/p')
call source_sync '{"name":"test_foundry"}' sources | has '"books":1' || fail "a repository of Foundry has no book"
"$bin" publish @test_foundry/one >/dev/null || fail "a book in Foundry cannot be made"
page /@test_foundry/one.html | grep "from Foundry" >/dev/null || fail "the book of Foundry is not served"
put 01_one.md '# One\n\nchanged there\n' >/dev/null
call source_sync '{"name":"test_foundry"}' sources >/dev/null; "$bin" refresh >/dev/null
until_has /@test_foundry/one.html "changed there" || fail "a change in Foundry does not reach the book"
"$bin" remove @test_foundry/one >/dev/null

# A book that breaks is a problem that stays, and is solved when the book is right again. So is a wrong link, as a warning.
problem() { call problem_list "{\"filter\":{\"book\":\"$id\",\"kind\":\"$1\",\"solved\":${2:-false}}}" problems; }
call problem_look '{}' problems | has '"looked_at"' || fail "nothing is looked at"
mv "$book/booklet.toml" "$book/booklet.keep"; printf 'title = "test_ broken\n' > "$book/booklet.toml"
"$bin" publish "$id" >/dev/null 2>&1 && fail "a broken booklet.toml is made"
problem book | has '"kind":"book"' || fail "a book that cannot be made is no problem"
one=$(problem book | sed -n 's/.*"id":"\([^"]*\)".*/\1/p')
mv "$book/booklet.keep" "$book/booklet.toml"; printf '# Inside\n\n[nowhere](99_none.md)\n' > "$book/02_inside.md"
call problem_retry "{\"id\":\"$one\"}" problems | has '"result":true' || fail "a problem cannot be tried again"
for _ in $(seq 100); do problem book true | grep -q '"solved_at"' && break; sleep 0.1; done
problem book true | has '"solved_at"' || fail "a problem is not solved when the book is right again"
problem text | has '"kind":"text"' || fail "a wrong link is no problem"
problem text | has '99_none.md' || fail "the problem does not say which link"
call problem_get '{"id":"0000"}' problems | has '"code":-32000' || fail "a problem that is not there is given"
call check_get '{}' publish | has '"minutes"' || fail "the check does not say how often"
for x in "$one" $(problem text | sed 's/"id":"/\n&/g' | sed -n 's/^"id":"\([^"]*\)".*/\1/p'); do call problem_forget "{\"id\":\"$x\"}" problems >/dev/null; done

# Settings are in Foundry; passwords are not for callers.
for _ in $(seq 50); do call repo_find_files '{"req":{"repo_name":"publisher","pattern":"*","directory":""}}' repo blood_foundry | grep -qF "sites/site/$site.otoml" && break; sleep 0.1; done
call repo_find_files '{"req":{"repo_name":"publisher","pattern":"*","directory":""}}' repo blood_foundry | has "sites/site/$site.otoml" || fail "the site is not in Foundry"
call reader_list '{}' readers | has '"error"' || fail "the hashes of passwords can be read"

# Gone from the site: gone from the temp space. Thrown away: made again.
made=$temp/styled/books/#test_brand/@test_source.html
[ -f "$made" ] || fail "$made is not there"
rm "$made"
for _ in $(seq 150); do [ -f "$made" ] && break; sleep 0.1; done
[ -f "$made" ] || fail "a page that was lost is not made again"
call site_delete "{\"sid\":\"$site\"}" sites | has true || fail "the site is not deleted"; site=
"$bin" clean >/dev/null
[ ! -e "$made" ] || fail "a page that nobody uses stays"
call source_delete "{\"sid\":\"$source\"}" sources | has true || fail "the source is not deleted"; source=
"$bin" clean >/dev/null
[ ! -e "$temp/sources/test_source" ] && [ -f "$book/01_one.md" ] || fail "a source is not taken away as it should"
call brand_delete '{"name":"test_brand"}' brands | has true || fail "the brand is not deleted"
call brand_get '{"name":"test_brand"}' brands | has '"error"' || fail "a deleted brand is there"
echo "all good"
