#!/usr/bin/env bash
# The installed program as a real service, under hero_proc and with the real hdocs.
# First: make run. It writes one small book in this repository, and takes it away again.
set -euo pipefail
cd "$(dirname "$0")/.."
name=blood_publisher
bin=${PATH_BIN:-$HOME/hero/bin}/$name
socket=${PATH_SOCKETS:-$HOME/hero/var/sockets}/local/$name/rpc_bin.sock
book=$PWD/docs/test_publisher_book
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
clean() { [ -z "$id" ] || "$bin" remove "$id" >/dev/null 2>&1 || true; rm -rf "$book"; [ $had_marker = 1 ] || rm -f docs/.collection_docs; rmdir docs 2>/dev/null || true; }
trap clean EXIT
printf 'title = "test_ publisher book"\n' > "$book/booklet.toml"
printf '# One\n\nfirst words\n' > "$book/01_one.md"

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
# hdocs itself tells the publisher: nobody asks it here.
hdocs build "$book" --format ebook --out "$HOME/hero/var/$name/test_hdocs" >/dev/null
rm -rf "$HOME/hero/var/$name/test_hdocs"
for _ in $(seq 100); do "$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null && break; sleep 0.1; done
"$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null || fail "hdocs did not make it publish again"
[ "$first" != "$(head_of "/$id.html" | grep -i '^etag:')" ] || fail "another page has the same etag"

for bad in /../hero_repo.toml /%2e%2e/schedule /nothing.html; do
    "$bin" fetch "$bad" >/dev/null 2>&1 && fail "$bad is served"
done

"$bin" --restart >/dev/null
"$bin" fetch "/$id.html" 2>/dev/null | grep "other words" >/dev/null || fail "the page is gone after a restart"
"$bin" remove "$id" | grep -q removed || fail "it is not removed"
[ "$(code fetch "/$id.html")" = 1 ] || fail "a removed page is still served"

"$bin" --stop >/dev/null
[ ! -e "$socket" ] || fail "a stopped server left its socket"
[ "$(code --status)" = 3 ] || fail "--status of a stopped service is not 3"
"$bin" --start >/dev/null
echo "all good"
