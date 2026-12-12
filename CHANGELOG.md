## [westlakethesis-v0.2.1](https://github.com/westlaketug/westlakethesis/releases/tag/2026-12-12)

- Hand the theme color to `beamertheme-westlake` through its `themeHTML` interface, so that the structure color is the Exploration Blue `00498F` of the university rather than the former `004686`.

## [westlakethesis-v0.2.0](https://github.com/westlaketug/westlakethesis/releases/tag/2026-12-10)

- Keep the key values verbatim in `\westlakeset`.
- Generate `CHANGELOG.md` from the `\changes` entries with `docext-extract-changes.lua`.

## [westlakethesis-v0.1.0](https://github.com/westlaketug/westlakethesis/releases/tag/2026-06-30)

- Load the class modules from the class options.
- Configure the bibliography for `beamer` and the poster; add the poster template.

## [westlakethesis-v0.0.2](https://github.com/westlaketug/westlakethesis/releases/tag/2026-06-18)

- Configure `gbt7714` for the thesis, `beamer` and poster bibliographies; under `beamer`, disable the DOI, URL and entry type and use `bibpunct = half`.

## [westlakethesis-v0.0.1](https://github.com/westlaketug/westlakethesis/releases/tag/2026-06-14)

- Provide the `westlakethesis` class with a Chinese and English cover and the thesis body; the body is parsed from the slash-separated fields.
- Split the runtime into `wu-depend.code.tex`, `wu-kernel.code.tex`, `wu-params.code.tex`, `wu-thesis.code.tex`, `wu-beamer.code.tex`, `wu-poster.code.tex` and `wu-usrdoc.code.tex`.
- Merge the runtime files into `westlakethesis.dtx` and build the bundle with `l3build`; add the demos and the test files for XeTeX and upTeX.
- Use the inner `ctex` interfaces and simplify the engine test; the same class serves XeTeX and upTeX.
- Implement the bare class, driver, kernel and parameter modules.
- Add the tag function and `\GetIdInfo`; write the documentation and initialise CI.
- Provide the class options and the `wu-l3xdoc` documentation mode.
- Provide the `beamer` mode and use the development channel.
- Provide the category keys and the DocStrip key sets; add the tests.
- Patch the `xeCJK` space under unexpanded tokens.
- Finish the `beamer` mode and reorder the variables.
- Provide the official Westlake colours.
- Provide the hologo and the Maple Mono monospace font; optimise the manual.
- Provide the `usrdoc` mode and the `zhlineskip` dependency.
- Provide the recommended-font mechanism and the `usrdoc` updates.
- Configure `hyperref` and document the package with `docext`.
- Finish the abstract and release v0.0.1.
