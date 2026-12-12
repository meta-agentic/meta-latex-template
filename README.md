# meta-latex-template

A ready-to-use repository for writing LaTeX documentation that has to hold up: a
research paper, a slide deck, a handbook, a textbook and a logo, all sharing one visual
identity and one bibliography, built reproducibly in the same TeX Live image
locally and in CI, with an adversarial review harness that keeps claims honest.

| Deliverable | Class | Source | Output |
|-------------|-------|--------|--------|
| **Paper** | ACM `acmart` | [`paper/`](paper/) | `paper/paper.pdf` |
| **Slides** | `beamer` + `Brand` theme | [`slides/`](slides/) | `slides/slides.pdf` |
| **Manual** | `tufte-book` | [`manual/`](manual/) | `manual/manual.pdf` |
| **Book** | `scrbook` + [`bookstyle.sty`](book/bookstyle.sty) | [`book/`](book/) | `book/book.pdf` |
| **Logo** | TikZ `standalone` | [`brand/`](brand/) | `brand/out/{logo,mark,wordmark}.{pdf,png,svg}` |

Keep the deliverables you need and delete the rest: the Makefile and CI build
whatever is present.

## Use this template

1. **Use this template → Create a new repository** above, or:
   ```bash
   gh repo create <owner>/<name> --template meta-agentic/meta-latex-template --private --clone
   ```
2. Make it yours:
   - `common/brand.sty`: set `\brandname` and the palette.
   - `common/macros.sty`: replace `\project` and add your terms.
   - `paper/paper.tex`, `slides/slides.tex`, `manual/manual.tex`, `book/book.tex`:
     title, authors (and, for the book, `\bookrepo`, the code repository).
   - `LICENSE`: choose the licence for your content (see below).
   - Delete any deliverable folder you will not use.
3. Build:
   ```bash
   make DOCKER=1 all     # first run pulls texlive/texlive:latest (~5 GB, one-off)
   ```

## Build

Everything is **pdfLaTeX + BibTeX**, driven by `latexmk` (`.latexmkrc`).

```bash
make all       # every deliverable present
make paper     # one deliverable
make logo      # brand PDFs into brand/out/
make raster    # + PNG/SVG (needs pdftocairo | inkscape | dvisvgm)
make clean
```

Prefix any target with `DOCKER=1` to run it inside `texlive/texlive:latest`, the
image CI uses, so nothing is installed on the host and local output matches CI.
A host build needs a full-enough distribution; a minimal one lacks `acmart` and
`tufte-book`. The authoritative build is CI
([`.github/workflows/latex.yml`](.github/workflows/latex.yml)); PDFs are uploaded
as workflow artifacts.

## The book

`book/` is a textbook that teaches with mathematics, code and exercises on the
same page. Its style, [`book/bookstyle.sty`](book/bookstyle.sty), is deliberately
opinionated, so a book does not start by choosing fonts:

| Element | Choice |
|---------|--------|
| Page | 7 × 10 in, two-sided, chapters open on the right (KOMA-Script `scrbook`) |
| Type | Palatino text and mathematics, sans-serif headings, Latin Modern code |
| Statements | Theorem, lemma, proposition, corollary, definition, example, remark: one counter per chapter |
| Notation | `\R`, `\vec`, `\mat`, `\abs`, `\norm`, `\floor`, `\fract`, `\dd`, `\E`, `\Var`; listed in the notation appendix |
| Boxes | Two only: `keyidea` (what the chapter must leave behind) and `\notebook{url}{text}` (the interactive version of a passage) |
| Code | `listings` with WGSL and TypeScript; `\coderef{path}` links a file in the code repository |
| Exercises | `exercise` per chapter; a `solution` written after it is collected and printed by `\printsolutions` |
| Back matter | Bibliography (natbib, the shared `refs.bib`), index (`\index`, makeindex) |
| Version | `make book` and CI stamp the tag or commit on the title and copyright pages |

### Write it in LaTeX or in Markdown

The folder says which, one file per chapter:

```
book/
├── book.tex          the book's frame: title, front matter, appendices, back matter
├── bookstyle.sty     the style
├── src/              LaTeX chapters (*.tex)       ← the template starts here
├── markdown/         Markdown chapters (*.md)     ← or here, never both
└── examples/markdown/  the worked chapter in Markdown, to copy from
```

1. **Pick one folder** and put the chapters there:
   - **LaTeX:** `book/src/*.tex`, with every macro and environment of
     `bookstyle.sty`. The template ships a worked chapter there; replace it.
   - **Markdown:** `book/markdown/*.md`, with LaTeX mathematics, for a book whose
     text also feeds a website. Start from `book/examples/markdown/`, and empty
     `book/src/`.
2. **Name the files in reading order:** `00-*` is front matter (the preface),
   `01`–`89` are chapters, `90`–`99` are appendices.
3. **Build:** `make book` (or `make DOCKER=1 book`) writes `book/book.pdf`. It
   finds the folder with chapters, converts Markdown with Pandoc 3 when needed,
   stamps the version, and stops with a message if both folders hold chapters.
   CI does the same on every push and uploads the PDF as an artifact.

On a host TeX that is not a full distribution (BasicTeX, a minimal TeX Live),
`make book` stops on the first missing package, such as `contour.sty`. Either
build in the CI image with `make DOCKER=1 book`, or add what the book loads:

```bash
sudo tlmgr update --self
sudo tlmgr install latexmk koma-script contour pgf tcolorbox environ tikzfill \
  pdfcol imakeidx cleveref siunitx translations enumitem xpatch booktabs \
  caption microtype natbib listings mathpazo fpl palatino helvetic lmodern ec
```

The Markdown route also needs Pandoc 3 (`brew install pandoc`).

To try the Markdown example without moving anything:
`cd book && ./build.sh examples/markdown && latexmk -pdf book.tex`.

Markdown conventions, converted by [`book/pandoc/book.lua`](book/pandoc/book.lua):

| Write in Markdown | Becomes |
|-------------------|---------|
| `# Title {#ch:x}`, `## Section`, `## Exercises {-}` | chapter, section, unnumbered section |
| `$x$`, `$$ … $$`, `$$ … \label{eq:x} $$` | inline, display, numbered equation |
| `::: {.theorem #thm:x title="Name"}` … `:::` | a statement (`theorem`, `lemma`, `proposition`, `corollary`, `definition`, `example`, `remark`, `proof`, `exercise`, `solution`, `keyidea`) |
| `::: {.notebook href="https://…"}` … `:::` | the *Try it* pointer |
| `[](#thm:x)`, `[](#thm:x){.Cref}` | `\cref`, `\Cref` |
| `` ```{.wgsl #lst:x caption="…"} `` | a numbered WGSL listing (also `ts`) |
| `` `path`{.coderef} `` | a link to a file in the code repository |
| `[]{.index entry="term"}` | an index entry |
| `[@key]` | a citation from `common/refs.bib` |

All the macros of `bookstyle.sty` (`\R`, `\norm`, `\dd`, `\SI`…) work inside
the mathematics. Keep a display equation in its paragraph (no blank line before
or after it) when the sentence continues.

## How it fits together

- [`common/brand.sty`](common/brand.sty): palette tokens, the mark, the wordmark
  and the lockup. The mark is the author's logo: the Latin participles
  *evolvens iterans* (unfolding, repeating) running around an infinity sign as
  one closed ribbon that passes behind itself, drawn in TikZ with its own fixed
  typeface so it looks the same in every document. Change a colour
  here and every document follows.
- [`common/macros.sty`](common/macros.sty): the canonical spelling of every term,
  and the editorial markers `\TODO{}`, `\CLAIM{}`, `\NEEDCITE` that render
  visibly in draft builds.
- [`common/refs.bib`](common/refs.bib): the single bibliography.
- [`review/`](review/): the write → review → fact-check → editor loop, the claims
  ledger, the reviewer rubric and the submission checklist. A claim ships only
  once it has survived.

Documents load the shared files by relative path (`\usepackage{../common/brand}`),
so there is no `TEXINPUTS` setup. Each document uses its native class; do not
graft thesis scaffolding onto them.

## Conventions

- One `.bib`, one processor (BibTeX). No biber, no xelatex.
- Branding and terminology live once, in `common/`. Never hard-code a colour or
  re-spell a term inline.
- No claim ships ungrounded, and no citation ships unopened.
- Keep the build green: CI must produce every PDF with zero errors.

## Licence

The template itself is MIT ([`LICENSE`](LICENSE)). Documents you write with it
are yours to license: a common choice is CC BY 4.0 for prose and figures and MIT
for build scripts and macros.
