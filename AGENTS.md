# westlakethesis

A LaTeX bundle for Westlake University dissertations: one DocStrip source, `westlakethesis.dtx`,
becomes the class `westlakethesis.cls` plus seven module files, and the same source typesets the
manual.  The class has four modes — `thesis`, `beamer`, `poster` and `usrdoc` — so a thesis, a
slide deck and a poster are one `\documentclass` apart.  The five files in `media/` are the only
images the bundle ships; the sibling checkout `../beamertheme-westlake` carries the theme and takes
this artwork from the installed bundle rather than shipping its own copy, so the two repositories
are released in lockstep.

## Shared rules

Repository etiquette, LaTeX writing style, `expl3` source style, manuals and DocStrip, the git/PR
workflow and tooling upkeep are **machine-global**: see the `repo-rules` skill at
`~/.config/opencode/skills/repo-rules/SKILL.md`.  Do not copy them here; the bullets below are this
repository's own exceptions and traps.

## Environment

- TeX Live 2026 at `/usr/local/texlive/2026`; `l3build` from it.  Every command runs in the
  repository root.
- Engines: the manual and the Ph.D. demo with `latexmk -pdfxe -xelatex=xelatex-dev`, the beamer demo
  with `pdflatex-dev`, the poster demo with `lualatex`; `build.lua`'s `specialtypesetting` table names
  the last two.
- The artwork pipeline is the one non-TeX dependency: ImageMagick 7 (`magick`), Inkscape and MuPDF
  (`mutool`), driven by `resources/make.sh`.
- `l3build doc` downloads `MapleMono-CN-unhinted.zip` (140 MB) from GitHub in `docinit_hook`; export
  `https_proxy`/`http_proxy` from `~/.config/opencode/proxy` for it, as for any bulk transfer.

## Project layout

| path | what it is |
|---|---|
| `westlakethesis.dtx` | the whole bundle: documentation, the class, and the seven module optionlists |
| `westlakethesis.ins` | DocStrip driver for `l3docstrip`; writes the class, the modules and `README.md` |
| `build.lua` | `l3build` configuration: version, date, engines, demos, changelog, CTAN upload |
| `westlakethesis-phd-demo.tex` | thesis-mode demo, built with `xelatex-dev` |
| `westlakethesis-beamer-demo.tex` | beamer-mode demo, built with `pdflatex-dev` |
| `westlakethesis-poster-demo.tex` | poster-mode demo, built with `lualatex` |
| `media/` | the five shipped binaries: logo, two badges, two background slices (force-added; `.gitignore` drops `*.pdf`) |
| `resources/` | artwork sources: the three SVGs and `make.sh` are tracked; the 17 MB `westlake-paint.png` master stays untracked |
| `reference.bib` | bibliography of the demos |
| `testfiles/` | `westlakethesis-thesis.lvt` and its expected logs for xetex and uptex |
| `scripts/get-extract-changes.sh` | fetches `scripts/docext-extract-changes.lua` (downloaded, ignored) |
| `CHANGELOG.md` | generated from the `\changes` entries by `l3build changelog` |
| `.github/` | `tl_packages`, three workflows, dependabot and funding |

Generated and ignored: `build/` (every `l3build` tree), `*.pdf` and `*.zip` at the root, the usual
LaTeX auxiliary files, the paint master under `resources/`, and the downloaded changelog extractor.

## Conventions and pitfalls

- **The two university colours have one home per layer.**  `Knowledge Orange` (`F18B1C`) and
  `Exploration Blue` (`00498F`) are l3color definitions at the top of the class, and the same two
  values are hard-coded in the tracked SVG artwork under `resources/`.  The beamer and poster modes
  hand the blue to the theme with `themeHTML = 00498F`; the theme's `accentHTML` (`F18B1C`) keeps its
  own default.  A colour that disagrees with `F18B1C`/`00498F` is a bug, not a design choice.
- **`media/*.pdf` are derived files that git tracks.**  They are regenerated from `resources/*.svg`
  by `resources/make.sh`, then force-added.  Rebuild them whenever the artwork changes, and check the
  result by decoding the PDF content streams, not by eye.
- **The PDF stamp is fixed and its width matters.**  `make.sh` writes
  `PdfDate=${PdfDate:-"D:20261212000000+08'00"}` — 2026-12-12 00:00:00 GMT+08:00, 22 columns, the
  width Inkscape writes — so that two runs leave `media/` byte-identical.  Never delete the
  `CreationDate` instead: it sits before the cross-reference table, so removing the line shifts every
  offset after it.  Measured on 2026-12-12: deleting it made XeTeX reject the images ("not a
  recognized image format") and `l3build check` failed on both engines, and a 20-column stamp
  (`D:202612120000+08'00`, the seconds missing) shortened the file by 2 bytes and left `mutool`
  "repairing PDF document".  `make.sh` asserts the byte count and the parsability after stamping, and
  a second run of `bash resources/make.sh` must leave `git status` clean.
- **`build/local` shadows the installed theme.**  `build.lua`'s `tex` wrapper prepends `../local` to
  `TEXINPUTS`, so a `beamerthemewestlake.sty` left in `build/local` is used instead of the one in
  `TEXMFHOME`.  Measured on 2026-12-12: a stale v0.2B copy there silently swallowed the class's
  `themeHTML` option and the demo kept the old colour.  Refresh it (or delete it) whenever the theme
  changes.
- **A release needs three edits, not one.**  The version and date live in `build.lua` and in the
  `\GetIdInfo` line of the dtx, and `changelog_tags` in `build.lua` needs the version-to-date line
  the release will carry, because the changelog heading links at that tag; without it the extractor
  invents `westlakethesis-vX.Y.Z` and the link 404s.
- **`l3build changelog` is a gate, not a convenience.**  CI reruns it and fails on any diff, and
  `build.lua` additionally refuses a `\changes` entry whose version and date are not on one line, or
  a date later than `date`.

## Workflows

```bash
l3build check --dev          # xetex + uptex testfiles; the routine check (~1 min)
l3build doc                  # manual, Ph.D., beamer and poster demos; needs the 140 MB font zip
l3build unpack               # class and modules into build/unpacked, README.md from the readme block
l3build changelog            # regenerate CHANGELOG.md; needs scripts/get-extract-changes.sh once
bash scripts/get-extract-changes.sh   # fetch the changelog extractor (network, once per clone)
l3build install              # install into TEXMFHOME (development only; releases come from git tags)
bash resources/make.sh       # regenerate media/ from resources/ (Inkscape, mutool, magick)
```

`l3build ctan` packages the bundle and `l3build upload` sends it to CTAN with credentials; both are
the release workflow's job, not a local habit.

## Validation

`l3build check --dev` must report `All checks passed` for both engines; the `.tlg` files are the
reference output and a diff in `build/test/*.diff` is the failure report.  The beamer and poster
demos are **not** covered by `check`: build them with `l3build doc` and confirm that
(a) no `! ` error is in their logs, and (b) the demo PDF still shows `00498F`/`F18B1C` — a colour
regression there means the theme or the artwork drifted, not the class.

## CI

| workflow | trigger | what it does |
|---|---|---|
| `test.yaml` | every push and pull request | matrix over ubuntu/macos/windows: changelog gate, `l3build check --dev`, diff artifacts on failure |
| `release.yaml` | a `20*` tag or manual dispatch | changelog gate, `l3build tag`, `l3build ctan`, `l3build upload`, then a release under a **date** tag |
| `cache.yaml` | daily 09:41 UTC | keeps the TeX Live cache warm for the other two |

The local/CI parity caveats are the two above: CI installs `beamertheme-westlake` from CTAN, so it
tests against the *released* theme, and CI builds with `xelatex-dev` from `.github/tl_packages` while
a local Tree may carry the release channel.

## Git style

See the global `repo-rules` skill for `type(scope): summary`, the commit gate and the PR workflow.
Repository scopes are the module names — `cls`, `kernel`, `keys`, `options`, `body`, `cover`, `bib`,
`fonts`, `colors`, `beamer`, `poster`, `usrdoc` — plus `demo`, `media`, `build` and `ci`.
