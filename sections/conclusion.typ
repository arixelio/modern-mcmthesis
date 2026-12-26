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

Replace the sample team, title, summary, chapters and appendix. Enable the
letter or memo in `main.typ` if needed. If you used AI, record each tool in
`sections/ai-report.typ`. Import `ai-cite` in the relevant chapter and
cite the registered ID with a call such as `#ai-cite("editor")`. Keep
`#ai-references()` in `main.typ` to list the tools.
#code("typst compile --input mode=contest main.typ output/draft/main.pdf", lang: "sh")
This checks the team number format, summary length and page count.
Review the English text, anonymity, citations and problem requirements yourself.

// Include the bibliography when previewing this chapter by itself.
#context if query(<mcm-summary-end>).len() == 0 {
  bibliography("../references.bib", style: "ieee")
}
