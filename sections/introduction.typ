#import "../template/guide.typ": source, code

= Getting started

Create the output directory at the project root. Compile once or use
`watch` to rebuild on save. Edit `contest` and `paper` in `config.typ`, then check
the first page. Quote the team number to preserve leading zeros.
#code("mkdir -p output/draft\ntypst compile main.typ output/draft/main.pdf\ntypst watch main.typ output/draft/main.pdf", lang: "sh")

#code("#let config = " + read("../config.typ").split("#let config = ").last().split("  layout:").first() + "  // ...\n)")

== Markup

Include a chapter with `#include "sections/model.typ"` in `main.typ`.
Start a heading with `=` and a subheading with `==`. Separate paragraphs
with a blank line. Adjust `layout.first-line-indent` in `config.typ`
to change the indent, or set it to `0pt` to turn it off.
#source(read("introduction.typ"))
// demo
*Decision.* Move bikes _before_ the first pickup.

- East needs nine bikes.
- West needs three.
// demo

== Applying the template

These lines come from `main.typ`. Import names with `#import` and insert
content with `#include`. The show rule passes the rest of the document to
`mcm`. The call to `.with` supplies the summary and AI records in advance.
The spread operator in `..config` passes each setting by name.
#code(read("../main.typ").split("// Replace").first())

In the `layout` dictionary of `config.typ`, change `outline-depth` to
`1`. Check page two for an outline with only top-level headings.
Set `show-outline` to `false` to remove the outline entirely.

== Local styling

Bind a value with `#let`. A set rule inside a content block applies only
to the rest of that block. Here the first line is centered and the
second returns to the paper’s paragraph style.
#source(read("introduction.typ"), index: 1)
// demo
#let bikes = 12
#[
  #set align(center)
  *Fleet size* · #bikes bikes
]

Each station starts with six bikes.
// demo
