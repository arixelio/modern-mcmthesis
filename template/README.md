# Modern MCMThesis

Run these commands beside `main.typ` to open the English tutorial. Typst 0.15.1 includes all the fonts it needs. The offline ZIP includes the library in `template/`. The regular ZIP and initialized projects require the pinned package. For a locally staged package, add `--package-path /path/to/packages` after `compile` or `watch`.

```sh
mkdir -p output/draft
typst compile main.typ output/draft/main.pdf
typst watch main.typ output/draft/main.pdf
```

1. Replace the sample values in `config.typ`. Keep the team number in quotes.
2. Write your English summary in `sections/summary.typ`. The template supplies the heading.
3. Arrange chapters in `main.typ` and replace each sample chapter. Remove the tutorial helpers with the examples.
4. Store figures, tables and code under `assets/`. Cite entries from `references.bib` with `@key`.
5. Record actual AI use in `sections/ai-report.typ`. Cite each tool with `#ai-cite("id")` and keep `#ai-references()`.

Separate paragraphs with a blank line. Summary and body paragraphs have a `1.5em` first-line indent, including after headings. Set `layout.first-line-indent` in `config.typ` to `0pt` for flush-left paragraphs with extra spacing.

Run `typst compile --input mode=contest main.typ output/draft/main.pdf` and review anonymity, language and problem requirements.

## ZIP only

After replacing the tutorial, use Python 3.11+ and Poppler to run `python3 -B template/scripts/paper.py submit`. This exports locally to `output/submission/`.

The starter uses MIT-0. The bundled library and scripts use MIT.
