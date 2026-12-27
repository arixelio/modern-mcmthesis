# Modern MCMThesis

Compile [main.typ](main.typ) at the repository root to read an English MCM/ICM tutorial. It asks how many bikes to move between two stations and pairs Typst source with the resulting equations, tables, figures and code listings. Both the checkout and the offline ZIP compile without a registry connection.

## Start writing

For a clean project, run `python3 -B template/scripts/package.py blank my-paper` or `just blank` from the repository. Open the new directory as your workspace. It includes a local library, draft configuration, empty summary and introduction, with no sample data. Existing directories are never overwritten.

To explore the tutorial, stay in this repository. Run `python3 -B template/scripts/paper.py build` to create `output/draft/main.pdf` and its parent directory. In an editor, preview `main.typ` to see the full layout.

The example uses [STIX Two Text and Math](https://github.com/stipub/stixfonts) and [Liberation Sans and Mono](https://github.com/liberationfonts/liberation-fonts), both under the SIL Open Font License. For bundled fonts only, comment out the active `fonts` block in `config.typ`. Create the preview directory, then compile once or watch for changes.

```sh
mkdir -p output/draft
typst compile main.typ output/draft/main.pdf
typst watch main.typ output/draft/main.pdf
```

1. Set the year, team, problem, title and keywords in [config.typ](config.typ). Quote the team number to preserve leading zeros.
2. Replace [sections/summary.typ](sections/summary.typ) with your English summary. The template adds its heading, keywords, page headers and table of contents.
3. Arrange chapters in [main.typ](main.typ). To start small, keep one chapter, comment out the bibliography and appendix, then replace that chapter with the snippet below. The tutorial uses `template/guide.typ`, `#source` and `// demo` to display source. You can remove them with the sample text.
4. Keep figures, data and code under [assets/](assets/). Paths resolve relative to the file using them. Add entries to [references.bib](references.bib), cite them with `@key` and include the bibliography once.
5. Enable the memo, letter or appendix under [sections/](sections/) as needed. Record actual AI use in [ai-report.typ](sections/ai-report.typ), import and call `#ai-cite("id")` in the chapter and keep `#ai-references()` in the entry file.

```typst
#import "../imports.typ": assumption

= Introduction
#assumption[No bikes return during the morning rush.] <rush>
Under @rush, each bike serves at most one rider.
```

### Custom fonts

In `config.typ`, set `layout.fonts` using `body` for body text, `heading` for titles and headings, `contents` for the contents title, `header` for running headers, `code` for raw text and listings, and `math` for equations. Choose a math font with OpenType math support. Each option accepts a family name or an ordered list such as `body: ("Times New Roman", "Libertinus Serif")`. Omitted options keep their own defaults.

Run `typst fonts` to find family names. For local files in `assets/fonts`, use `typst fonts --font-path assets/fonts` and `typst compile --font-path assets/fonts main.typ output/draft/main.pdf`. Pass the same flag to `typst watch`.

### Paragraphs and layout

Separate paragraphs with a blank line. Summary and body paragraphs start with a `1.5em` indent (18 pt), including the first paragraph after a heading or figure. In [config.typ](config.typ), set `layout.first-line-indent` to `2em` for a deeper indent or `0pt` for flush-left paragraphs with more space between them. For a sentence that continues after a display equation, use `#par(first-line-indent: 0pt)[where $x$ is the number of bikes moved.]` for that paragraph.

The `layout` dictionary defaults to US Letter, two outline levels, continuous figure numbering and equation numbers for referenced displays. Adjust `paper-size`, `outline-depth`, `figure-numbering` and `equation-numbering` there. Typography and spacing defaults live in [theme.typ](template/styles/theme.typ).

### Check your paper

Build and watch use the configured mode. Submission always uses contest mode. After replacing the sample content, run the following checks.

```sh
typst compile --input mode=contest main.typ output/draft/main.pdf
python3 -B template/scripts/paper.py submit
```

The first command runs the template checks. The optional second command uses Python 3.11+ and Poppler to check and export `output/submission/<team>.pdf` locally. It rejects the sample team number, placeholder titles, known tutorial excerpts and existing filenames. Review the full PDF for any remaining sample content. Nothing is uploaded. Manually review anonymity, English text, citations and [season requirements](https://contest.comap.com/undergraduate/contests/mcm/instructions.html).

## Maintain and distribute the template

The [template/](template/) directory contains the library and maintenance tools. [imports.typ](imports.typ) loads [template/lib.typ](template/lib.typ). The [manifest](template/typst.toml) describes the staged package. The packager copies the root paper into its `paper/` directory and pins the library import to the package version.

```sh
python3 -B template/scripts/verify.py
python3 -B template/scripts/package.py release
typst init --package-path output/package/packages @preview/modern-mcmthesis:1.0.0 output/my-paper
typst compile --package-path output/package/packages output/my-paper/main.typ
```

- Tests require Python and Poppler.
- `output/package/` contains the tutorial, two ZIPs, a staged package and checksums. Pass a fresh destination after `release` for further exports. The packager renders the thumbnail from page one. It skips hidden files, symlinks, caches and unsupported asset extensions. Review the asset types in [package.py](template/scripts/package.py) before distributing a project.
- This package is unpublished. Use the local package path above for the regular ZIP and `typst init`. The offline ZIP includes `template/lib.typ`. To build it separately, run `python3 -B template/scripts/package.py offline output/paper.zip`.
- The optional [Justfile](Justfile) includes `just build` and `just watch`. Both write `output/draft/main.pdf`. Git ignores the entire `output/` directory.

## Credits and licensing

Inspired by [mcmthesis](https://github.com/latexstudio-org/mcmthesis) v6.3.3 (LPPL 1.3c or later). The library and scripts use [MIT](LICENSE). Starter and example code use [MIT-0](template/LICENSE-MIT-0). Original documentation uses [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
