#import "../template/guide.typ": source

= Assumptions

Import each helper in the chapter that uses it. Parentheses hold arguments
and brackets hold content. The template numbers each assumption and places
its reason below it. Add a label in angle brackets and cite it with `@`.
#source(read("assumptions.typ"))
// demo
#import "../imports.typ": assumption
#assumption(
  title: [One pickup window],
  reason: [All rides last longer than the window.],
)[No bike returns before the rush ends.] <no-return>

Under @no-return, each bike serves at most one rider.
// demo

== A bound

State an upper bound with `theorem` and explain it with `proof`.
The template numbers theorems by chapter and supplies the end mark.
#source(read("assumptions.typ"), index: 1)
// demo
#import "../imports.typ": theorem, proof
#theorem[At most 12 riders can get a bike.] <bound>
#proof[There are 12 bikes and no returns.]
// demo
