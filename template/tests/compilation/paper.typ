#import "../../lib.typ": mcm, listing

#let input = sys.inputs
#let case = input.at("case", default: "normal")
#let layout = (
  show-title: case != "hidden",
  show-keywords: case != "hidden",
  show-outline: case != "plain",
  outline-depth: if case == "deep" { 3 } else { 2 },
  density: input.at("density", default: "balanced"),
  paper-size: input.at("size", default: "us-letter"),
)
#if case == "fonts" {
  layout.fonts = (
    body: ("New Computer Modern", "Libertinus Serif"),
    heading: "New Computer Modern",
    header: "New Computer Modern",
    code: "New Computer Modern",
    math: "New Computer Modern Math",
  )
}
#if case == "bad-font" { layout.fonts = (code: ("Valid", "")) }
#let indents = (flush: 0pt, wide: 2em, negative: -1em, unitless: 2)
#if case in indents { layout.first-line-indent = indents.at(case) }
#show: mcm.with(
  mode: "contest",
  contest: (
    team: if case == "team" { "ABC" } else { "0012345" },
    problem: if case == "problem" { "" } else { "D" },
    year: if case == "year" { 2099 } else { 2027 },
  ),
  paper: (
    title: [Transit Model],
    keywords: if case == "empty" { () } else { ("trains", "reliability") },
  ),
  layout: if case == "typo" { (..layout, colour: true) } else { layout },
  summary: if case == "comments" [
    // Write a summary here.
  ] else if case == "missing" { [] } else if case == "long" {
    [Start of summary #pagebreak() End of summary]
  } else { [Test summary.] },
)

= Network
== Method
=== Evidence
This is the body.

Second paragraph. \
Continuation line.

- Item one.

- Item two.

#figure([Chart], caption: [Illustration.])
After the figure.
#if case == "references" [
  See @sample.
  #bibliography(bytes("@book{sample, title={Sample Title}}"), style: "ieee")
]
#if case == "extra" [#pagebreak() Continued.]

#if case == "fonts" [
  Inline `code` and $a+b$.
  #listing("sample")
]
