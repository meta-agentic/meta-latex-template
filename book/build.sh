#!/usr/bin/env sh
# build.sh — convert the book's Markdown (src/*.md) to LaTeX in gen/.
#
# File names order the book and place each file:
#   00-*   front matter (preface)  -> gen/front.tex
#   01-89  chapters                -> gen/main.tex
#   90-99  appendices              -> gen/appendix.tex
# then stamps the version into version.tex (BOOK_VERSION, else the tag or
# commit, "-dirty" if uncommitted). book.tex inputs the three lists.
# Run from book/; needs pandoc 3.
set -eu
mkdir -p gen
printf '' > gen/front.tex
printf '' > gen/main.tex
printf '' > gen/appendix.tex
for f in src/*.md; do
  name=$(basename "$f" .md)
  pandoc "$f" -f markdown -t latex --natbib --top-level-division=chapter \
    --lua-filter=pandoc/book.lua -o "gen/$name.tex"
  case "$name" in
    00-*) list=front ;;
    9[0-9]-*) list=appendix ;;
    *) list=main ;;
  esac
  printf '\\input{gen/%s}\n' "$name" >> "gen/$list.tex"
done
version=${BOOK_VERSION:-$(git describe --tags --always --dirty 2>/dev/null || echo draft)}
printf '\\def\\bookversion{%s}\n' "$version" > version.tex
