#!/usr/bin/env bash
# The installed program as a real service, under hero_proc and with the real hdocs.
# First: make run. It writes one small book in this repository, and takes it away again.
set -euo pipefail
cd "$(dirname "$0")/.."
name=blood_publisher
bin=${PATH_BIN:-$HOME/hero/bin}/hpub
socket=${PATH_SOCKETS:-$HOME/hero/var/sockets}/local/$name/rpc_bin.sock
book=$PWD/docs/test_publisher_book
look=$PWD/docs/test_publisher_look
id=
fail() { echo "WRONG: $*" >&2; exit 1; }
code() { local c=0; "$bin" "$@" >/dev/null 2>&1 || c=$?; echo $c; }
# The status line and headers go to the error output, the page to the normal one.
head_of() { "$bin" fetch "$1" 2>&1 >/dev/null || true; }

[ "$(code --status)" = 0 ] || fail "it does not run: make run"
[ "$(code --nonsense)" = 2 ] || fail "a wrong command is not 2"
[ ! -e "$book" ] || fail "$book is there already"
had_marker=0; [ -e docs/.collection_docs ] && had_marker=1
mkdir -p "$book"
[ $had_marker = 1 ] || touch docs/.collection_docs
site=
call() { # call METHOD PARAMS [DOMAIN] [SERVICE]: as JSON through hero_router, as an app does it
    curl -s -m 20 --unix-socket "${PATH_SOCKETS:-$HOME/hero/var/sockets}/local/hero_router/rpc.sock" -H 'content-type: application/json' \
        -d "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"$1\",\"params\":$2}" "http://local/local/${4:-$name}/api/${3:-sites}/rpc"
}
said() { # the result is this; else the whole answer is shown
    local got; got=$(cat); case $got in *"\"result\":$1"*) ;; *) echo "answer: $got" >&2; return 1 ;; esac
}
clean() { [ -z "${link:-}" ] || call link_delete "{\"sid\":\"$link\"}" links >/dev/null || true; [ -z "$site" ] || call site_delete "{\"sid\":\"$site\"}" >/dev/null || true; [ -z "$id" ] || "$bin" remove "$id" >/dev/null 2>&1 || true; rm -rf "$book" "$look" "${PATH_VAR:-$HOME/hero/var}/$name"/temp/styled/*/"$(basename "$PWD")/docs/test_publisher_look"; [ $had_marker = 1 ] || rm -f docs/.collection_docs; rmdir docs 2>/dev/null || true; }
trap clean EXIT
printf 'title = "test_ publisher book"\n' > "$book/booklet.toml"
printf '# One\n\nfirst words\n' > "$book/01_one.md"
# With a template of its own: found, wherever the service was started.
mkdir "$book/templates"
printf 'name = "test_own"\ndisplay_name = "test_ own"\ndescription = "test_"\nmode = "light"\n' > "$book/templates/test_own.toml"
printf 'template = "test_own"\n' >> "$book/booklet.toml"

id=$("$bin" list "test_ publisher book" | grep -o '[^ ]*test_publisher_book' | head -1)
[ -n "$id" ] || fail "the book is not found"
"$bin" publish "$book" | grep -qF "/$id.html" || fail "it does not say where the page is"
"$bin" fetch "/$id.html" 2>/dev/null | grep "first words" >/dev/null || fail "the page is not served"
first=$(head_of "/$id.html" | grep -i '^etag:')
head_of "/$id.html" | grep -qi '^x-hero-publisher: 1' || fail "the page does not say who serves it"
"$bin" fetch / 2>/dev/null | grep -F "$id.html" >/dev/null || fail "the index does not have it"

"$bin" publish "$id" | grep -q "nothing changed" || fail "the same sources gave another page"
"$bin" list "test_ publisher book" | grep -q '^\*' || fail "a book that was just made counts as old"
# Things hdocs repairs in the source of its own accord. We publish what is not ours: hands off.
printf '### Too deep\n\n[gone](../../../nothing.md)\n' > "$book/02-A Page.md"
before=$(cd "$book" && find . -type f -exec sha1sum {} + | sort)
"$bin" publish "$id" >/dev/null
[ "$before" = "$(cd "$book" && find . -type f -exec sha1sum {} + | sort)" ] || fail "publishing changed the sources"
"$bin" fetch "/$id.html" 2>/dev/null | grep "Too deep" >/dev/null || fail "the new chapter is not in the page"
rm "$book/02-A Page.md"
printf '# One\n\nother words\n' > "$book/01_one.md"
"$bin" list "test_ publisher book" | grep -q '^!' || fail "a newer source is not seen"
# hdocs in Blood does not tell the publisher of a build: a refresh finds the newer source.
"$bin" refresh >/dev/null
for _ in $(seq 100); do "$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null && break; sleep 0.1; done
"$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null || fail "a refresh did not publish the newer source"
[ "$first" != "$(head_of "/$id.html" | grep -i '^etag:')" ] || fail "another page has the same etag"

for bad in /../hero_repo.toml /%2e%2e/schedule /nothing.html; do
    "$bin" fetch "$bad" >/dev/null 2>&1 && fail "$bad is served"
done

# A site: the same book as page and PDF, at a path of its own.
one() { printf '{"data":{%s"name":"test_site","title":"test_ site","enabled":true,"open":false,"sections":[{"title":"One","books":[{"book":"%s","form":"%s","path":"%s","line":""}]}]}}' "$1" "$2" "$3" "$4"; }
site=$(call site_set "$(one "" "$id" both a_book)" | sed -n 's/.*"result":"\([^"]*\)".*/\1/p')
[ -n "$site" ] || fail "the site is not made"
call site_check '{"site_name":"test_site"}' | grep -q 'pdf not made' || fail "a PDF that is not there is not told"
call site_publish '{"site_name":"test_site"}' | grep -q '"result":1' || fail "the site does not make its book"
for _ in $(seq 100); do call site_check '{"site_name":"test_site"}' | grep -qF '"result":[]' && break; sleep 0.1; done
call site_check '{"site_name":"test_site"}' | grep -qF '"result":[]' || fail "the book of the site is not made"
"$bin" fetch /test_site/ 2>/dev/null | grep -F 'href="a_book/"' >/dev/null || fail "the page of the site has no link to the book"
"$bin" fetch /test_site/a_book/ 2>/dev/null | grep "other words" >/dev/null || fail "the book is not on the site"
head_of /test_site/a_book/ | grep -qi '^x-hero-publisher: /test_site/_events' || fail "the page does not say where its news is"
"$bin" fetch /test_site/a_book/test_publisher_book.pdf 2>/dev/null | head -c 5 | grep -q '%PDF-' || fail "the PDF is not on the site"
"$bin" fetch /test_site/_background.jpg 2>/dev/null | cmp -s - server/assets/background.jpg || fail "the picture behind the page is another one"
for bad in /test_site/a_book/booklet.toml /test_site/nothing/ /test_site/a_book/../../x; do
    "$bin" fetch "$bad" >/dev/null 2>&1 && fail "$bad is served"
done
# In the look of another book: a page of its own, and the book itself stays as it is.
mkdir -p "$look/title" "$look/templates"
printf 'title = "test_ publisher look"\ntemplate = "test_red"\n' > "$look/booklet.toml"
printf 'name = "test_red"\nmode = "dark"\n[colors]\nprimary = "#fe0102"\n' > "$look/templates/test_red.toml"
printf '<style>\n:root{--test-look:one}\n</style>\n\n# Look\n' > "$look/title/title.md"
printf '# Look\n\nits words\n' > "$look/01_look.md"
plain=$("$bin" fetch "/$id.html" 2>/dev/null | sha1sum)
styled() { one "\"sid\":\"$site\"," "$id" "$1" a_book | sed "s|\"sections\"|\"style_from\":\"${id%/*}/test_publisher_look\",\"sections\"|"; }
call site_set "$(styled both)" | grep -q '"result"' || fail "a site does not take a look"
call site_check '{"site_name":"test_site"}' | grep -q 'html not made' || fail "a book in another look counts as made"
call site_publish '{"site_name":"test_site"}' >/dev/null
for _ in $(seq 100); do call site_check '{"site_name":"test_site"}' | grep -qF '"result":[]' && break; sleep 0.1; done
"$bin" fetch /test_site/a_book/ 2>/dev/null | grep -F -- '--test-look:one' >/dev/null || fail "the book has not the look of the other"
"$bin" fetch /test_site/a_book/ 2>/dev/null | grep "other words" >/dev/null || fail "the book lost its words"
"$bin" fetch /test_site/a_book/test_publisher_book.pdf 2>/dev/null | head -c 5 | grep -q '%PDF-' || fail "there is no PDF in the look"
"$bin" fetch /test_site/ 2>/dev/null | grep -F '_look.css' >/dev/null || fail "the page of the site has not the look"
"$bin" fetch /test_site/_look.css 2>/dev/null | grep -F -- '--test-look:one' >/dev/null || fail "the style sheet of the site is another one"
[ "$plain" = "$("$bin" fetch "/$id.html" 2>/dev/null | sha1sum)" ] || fail "the book itself has changed"
sed -i 's/look:one/look:two/' "$look/title/title.md"
"$bin" refresh >/dev/null
for _ in $(seq 100); do "$bin" fetch /test_site/a_book/ 2>/dev/null | grep -F -- '--test-look:two' >/dev/null && break; sleep 0.1; done
"$bin" fetch /test_site/a_book/ 2>/dev/null | grep -F -- '--test-look:two' >/dev/null || fail "a change of the look does not reach the book"
call site_set "$(styled both | sed 's/test_publisher_look/a|b/')" | grep -q '"error"' || fail "a site takes a look that is no book"
call site_set "$(one "\"sid\":\"$site\"," "$id" html a_book)" >/dev/null
"$bin" fetch /test_site/a_book/ 2>/dev/null | grep -F -- '--test-look' >/dev/null && fail "the look stays when it is taken off"
"$bin" fetch /test_site/a_book/test_publisher_book.pdf >/dev/null 2>&1 && fail "a PDF is given that the site does not show"
call site_set "$(one "" "../../etc" html a_book)" | grep -q '"error"' || fail "a site takes a book outside the code folder"
call site_set "$(one "" "$id" html b_book)" | grep -q 'already used' || fail "two sites have one name"

# Secret links: to the book, and to the whole site without its login. A visitor comes through a door of a proxy.
visit() { # visit METHOD PATH [BODY]: the status, and on the next lines the headers
    python3 - "$@" <<'P'
import json, os, subprocess, sys
body = sys.argv[3] if len(sys.argv) > 3 else ""
req = {"method": sys.argv[1], "path": sys.argv[2], "body": list(body.encode()), "headers": [{"name": n, "value": v} for n, v in
       (("x-hero-person", ""), ("x-forwarded-for", "81.82.7.12"), ("user-agent", "Mozilla/5.0 (Windows NT 10.0) Chrome/130.0"))]}
sock = os.environ.get("PATH_SOCKETS", os.path.expanduser("~/hero/var/sockets")) + "/local/hero_router/rpc.sock"
out = subprocess.run(["curl", "-s", "-m", "20", "--unix-socket", sock, "-H", "content-type: application/json", "-d", "@-", "http://local/local/blood_publisher/api/http/rpc"],
                     input=json.dumps({"jsonrpc": "2.0", "id": 1, "method": "http_request", "params": {"req": req}}).encode(), capture_output=True).stdout
r = json.loads(out)["result"]
print(r["status"])
for h in r["headers"]: print(h["name"] + ": " + h["value"])
P
}
field() { sed -n "s/.*\"$1\":\"\([^\"]*\)\".*/\1/p" | head -1; }
made=$(call link_make "{\"ask\":{\"count\":1,\"name\":\"test_ reader\",\"note\":\"\",\"tags\":[\"Test_\"],\"site\":\"\",\"book\":\"$id\",\"form\":\"html\"}}" links)
token=$(printf '%s' "$made" | field token); link=$(printf '%s' "$made" | grep -o '"sid":"[^"]*"' | head -1 | cut -d'"' -f4)
[ ${#token} = 26 ] && [ -n "$link" ] || fail "no link is made: $made"
[ "$(visit GET "/v/$token/" | head -1)" = 200 ] || fail "a link does not open its book"
visit GET "/v/$token/" | grep -qi '^referrer-policy: no-referrer' || fail "the address of a link goes to other sites"
visit GET "/v/$token" | grep -q "^location: /v/$token/" || fail "a link without its slash does not lead on"
"$bin" fetch "/v/$token/" 2>/dev/null | grep -F '_seen' >/dev/null || fail "the page of a link does not measure"
"$bin" fetch "/$id.html" 2>/dev/null | grep -F '_seen' >/dev/null && fail "a page of the index measures"
for bad in "/v/" "/v/$token/../x" "/v/$token/booklet.toml" "/v/aaaaaaaaaaaaaaaaaaaaaaaaaa/" "/v/${token%?}/" "/$id.html" "/test_site/"; do
    [ "$(visit GET "$bad" | head -1)" != 200 ] || fail "$bad is open to a visitor"
done
beat='{"id":"0123456789abcdef0123456789abcdef","seconds":2,"source":"mail.example","place":"Europe/Brussels","language":"nl","parts":[{"title":"One","seconds":2}]}'
[ "$(visit POST "/v/$token/_seen" "$beat" | head -1)" = 204 ] || fail "a view is not taken"
[ "$(visit POST "/v/$token/_seen" "not json" | head -1)" = 400 ] || fail "nonsense is taken as a view"
seen=$(call view_list "{\"filter\":{\"link\":\"$link\",\"days\":1,\"limit\":10}}" links)
for want in '"seconds":2' 'Europe/Brussels' '81.82.7.x' 'Chrome, Windows' 'mail.example' '"title":"One"'; do printf '%s' "$seen" | grep -qF "$want" || fail "the view does not have $want: $seen"; done
printf '%s' "$seen" | grep -qF '81.82.7.12' && fail "the whole address of a reader is kept"
call view_totals "{\"filter\":{\"link\":\"$link\",\"days\":1,\"limit\":1}}" links | grep -q '"views":1' || fail "the view is not counted"
whole=$(call link_make "{\"ask\":{\"count\":1,\"name\":\"test_ site\",\"note\":\"\",\"tags\":[],\"site\":\"$site\",\"book\":\"\",\"form\":\"html\"}}" links)
wtoken=$(printf '%s' "$whole" | field token); wlink=$(printf '%s' "$whole" | grep -o '"sid":"[^"]*"' | head -1 | cut -d'"' -f4)
[ "$(visit GET "/test_site/" | head -1)" = 401 ] || fail "the site does not ask for its login"
[ "$(visit GET "/v/$wtoken/" | head -1)" = 200 ] || fail "a link to a site does not open it"
[ "$(visit GET "/v/$wtoken/a_book/" | head -1)" = 200 ] || fail "a book of the site is not open through its link"
visit GET "/v/$wtoken/a_book" | grep -q "^location: /v/$wtoken/a_book/" || fail "a link to a site leads out of itself"
call link_delete "{\"sid\":\"$wlink\"}" links | said true || fail "the link to the site is not deleted"
[ "$(visit GET "/v/$wtoken/" | head -1)" = 404 ] || fail "a deleted link still opens"
row="\"sid\":\"$link\",\"token\":\"$token\",\"tags\":[],\"book\":\"$id\",\"form\":\"html\""
call link_set "{\"data\":{$row,\"enabled\":false}}" links >/dev/null
[ "$(visit GET "/v/$token/" | head -1)" = 404 ] || fail "a link that is off still opens"
call link_set "{\"data\":{$row,\"enabled\":true,\"ends_at\":1700000000}}" links >/dev/null
[ "$(visit GET "/v/$token/" | head -1)" = 404 ] || fail "a link that is over still opens"
call link_delete "{\"sid\":\"$link\"}" links | said true || fail "the link is not deleted"
call view_list "{\"filter\":{\"link\":\"$link\",\"days\":1,\"limit\":10}}" links | grep -qF '"result":[]' || fail "the views of a deleted link are kept"
link=

"$bin" --restart >/dev/null
"$bin" fetch /test_site/ 2>/dev/null | grep "test_ site" >/dev/null || fail "the site is gone after a restart"
# hero_router may say for a moment that the service is not there.
for _ in $(seq 100); do call site_login_list '{"site_name":"test_site"}' | grep -q '"result"' && break; sleep 0.1; done
reader_rows() { call repo_find_files "{\"req\":{\"repo_name\":\"publisher\",\"pattern\":\"_osis/publisher/system/readers/*\",\"directory\":\"_osis/publisher/system/readers\"}}" repo blood_foundry | grep -o '"path"' | wc -l; }
logins=$(reader_rows)
call site_login_set '{"login":{"site_name":"test_site","user":"test_u","password":"test_p"}}' | said true || fail "the login is not set"
for _ in $(seq 50); do [ "$(reader_rows)" = $((logins + 1)) ] && break; sleep 0.1; done
[ "$(reader_rows)" = $((logins + 1)) ] || fail "the login does not come in Foundry"
[ "$(visit GET /test_site/ | head -1)" = 401 ] || fail "the site is open"
call site_delete "{\"sid\":\"$site\"}" | said true || fail "the site is not deleted"
for _ in $(seq 50); do [ "$(reader_rows)" = "$logins" ] && break; sleep 0.1; done
[ "$(reader_rows)" = "$logins" ] || fail "the logins of a deleted site are kept"
site=
"$bin" fetch /test_site/ >/dev/null 2>&1 && fail "a deleted site is still served"
"$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null || fail "the page is gone after a restart"

# A finished book is shown as it is.
printf '<p>as it came</p>\n' > "$book/ready.html"
printf '%%PDF-1.7\n' > "$book/ready.pdf"
"$bin" publish "$book" >/dev/null || fail "a finished book is refused"
for _ in $(seq 50); do [ "$("$bin" fetch "/$id.html" 2>/dev/null)" = "<p>as it came</p>" ] && break; sleep 0.1; done
[ "$("$bin" fetch "/$id.html" 2>/dev/null)" = "<p>as it came</p>" ] || fail "a finished book is not shown as it is"
packed=${PATH_VAR:-$HOME/hero/var}/$name/temp/books/$id.html.gz
[ "$(gzip -dc "$packed")" = "<p>as it came</p>" ] || fail "its compressed copy is not the same"
"$bin" remove "$id" | grep -q removed || fail "it is not removed"
[ ! -e "$packed" ] || fail "the compressed copy of a removed page is kept"
[ "$(code fetch "/$id.html")" = 1 ] || fail "a removed page is still served"

"$bin" --stop >/dev/null
[ ! -e "$socket" ] || fail "a stopped server left its socket"
[ "$(code --status)" = 3 ] || fail "--status of a stopped service is not 3"
"$bin" --start >/dev/null
echo "all good"
