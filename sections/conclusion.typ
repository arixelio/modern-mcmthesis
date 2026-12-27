#import "../template/guide.typ": source, code

= Citations and submission

Store the entry in `references.bib` at the root. Cite its key with `@`.
The bibliography call in `main.typ` lists cited works after this chapter.
#code(read("../references.bib"), lang: "bib")
#source(read("conclusion.typ"))
// demo
For more examples of Typst markup, see @typst-docs.
// demo

== Preparing your paper

Replace all sample content and enable any required letter or memo in
`main.typ`. Record AI use in `sections/ai-report.typ`. Import `ai-cite`
where needed, cite each tool with its ID (e.g., `#ai-cite("editor")`),
and keep `#ai-references()` in `main.typ`.
#code("typst compile --input mode=contest main.typ \\\n  output/draft/main.pdf", lang: "sh")
This checks the team number format, summary length and page count.
Review the English text, anonymity, citations and problem requirements yourself.

// Include the bibliography when previewing this chapter by itself.
#context if query(<mcm-summary-end>).len() == 0 {
  bibliography("../references.bib", title: [References], style: "ieee")
}
