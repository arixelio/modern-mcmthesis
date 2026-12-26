#import "../../components/lib.typ": *
#set page(width: 420pt, height: 305pt, margin: 24pt)
#set heading(numbering: "1.1")
#show: academic
#block(height: 180pt)[Before chart]
#figure(grid(columns: 1, row-gutter: 12pt, ..range(6).map(i => [Bar #i])),
  kind: image, caption: [Whole chart])
#pagebreak()
= Long samples
#let many = range(30).map(n => ("Item " + str(n), "42"))
#notations(many)
#data-table((("Route", "Value"),) + many)
#listing(range(1, 45).map(i => "sample-" + str(i)).join("\n"))
#let prose = [#lorem(180) FINISH]
#for component in (assumption, theorem, lemma, definition, proposition, corollary,
                   example, remark, proof, algorithm, letter, memo, note, highlight) {
  component(prose)
}
#subfigures(..range(12).map(i => subfigure([#lorem(20) PANEL])))
#appendices[
  = Long appendix
  #prose
]
