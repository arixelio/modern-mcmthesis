#import "../core/config.typ": blank
#import "numbering.typ": statements, chapter-number

// A shared native figure kind gives the six statements a single counter,
// while each statement keeps its own reference supplement.
#let claim(name, title: none, body) = figure(
  kind: statements, supplement: name, caption: title,
  numbering: chapter-number, outlined: false,
  emph(body),
)

#let theorem = claim.with([Theorem])
#let lemma = claim.with([Lemma])
#let definition = claim.with([Definition])
#let proposition = claim.with([Proposition])
#let corollary = claim.with([Corollary])
#let example = claim.with([Example])

#let proof(title: none, body) = block(width: 100%)[
  #strong(if blank(title) { [Proof.] } else { title })
  #body #h(1fr) $square.stroked$
]

#let remark(title: none, body) = block(width: 100%)[
  #strong(if blank(title) { [Remark.] } else { title }) #body
]

#let assumption(title: none, reason: none, body) = figure(
  kind: "mcm-assumption", supplement: [Assumption], caption: title,
  numbering: "1", outlined: false,
  {
    body
    if not blank(reason) {
      parbreak()
      [_Justification._ #reason]
    }
  },
)
