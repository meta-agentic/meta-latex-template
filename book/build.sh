#!/usr/bin/env sh
# build.sh — prepare the book's sources for book.tex, in gen/.
#
# A book is written in LaTeX or in Markdown: one file per chapter in src/
# (or in the folder BOOK_SRC names), with the extension saying which.
#   *.tex  used as it is (\input from where it lies)
#   *.md   converted by Pandoc 3 and pandoc/book.lua to gen/<name>.tex
# src/ starts with the LaTeX example; examples/markdown/ holds the same book
# in Markdown (build it with BOOK_SRC=examples/markdown).
# Both can sit in one folder, for example while a book moves from one to the
# other, but two files may not share a name.
#
# File names order the book and place each file:
#   00-*   front matter (preface)  -> gen/front.tex
#   01-89  chapters                -> gen/main.tex
#   90-99  appendices              -> gen/appendix.tex
# then stamps the version into version.tex (BOOK_VERSION, else the tag or
# commit, "-dirty" if uncommitted). book.tex inputs the three lists.
# Run from book/.
set -eu
src=${BOOK_SRC:-src}
mkdir -p gen
printf '' > gen/front.tex
printf '' > gen/main.tex
printf '' > gen/appendix.tex
seen=' '
for file in $(cd "$src" && ls *.md *.tex 2>/dev/null | sort); do
  f="$src/$file"
  name=${file%.*}
  case "$seen" in
    *" $name "*) echo "build.sh: $src has both $name.md and $name.tex" >&2; exit 1 ;;
  esac
  seen="$seen$name "
  case "$file" in
    *.md)
      pandoc "$f" -f markdown -t latex --natbib --top-level-division=chapter \
        --lua-filter=pandoc/book.lua -o "gen/$name.tex"
      target="gen/$name" ;;
    *.tex)
      target="$src/$name" ;;
  esac
  case "$name" in
    00-*) list=front ;;
    9[0-9]-*) list=appendix ;;
    *) list=main ;;
  esac
  printf '\\input{%s}\n' "$target" >> "gen/$list.tex"
done
if [ "$seen" = ' ' ]; then echo "build.sh: no .md or .tex files in $src" >&2; exit 1; fi
version=${BOOK_VERSION:-$(git describe --tags --always --dirty 2>/dev/null || echo draft)}
printf '\\def\\bookversion{%s}\n' "$version" > version.tex
