#import "../template/guide.typ": source

= Comparing transfers

Describe inputs and outputs with `algorithm`. A leading `+` numbers each step.
Use inline math to name the objective $S(x)$ in each step.
#source(read("model.typ"))
// demo
#import "../imports.typ": algorithm
#algorithm(title: [Select a transfer],
  input: [Truck capacity of four bikes],
  output: [Smallest optimal transfer],
)[
  + For each $x$ from 0 to 4, compute $S(x)$.
  + Keep the first $x$ with the largest $S(x)$.
] <search>
// demo

== Including code

The path in `read` is relative to this chapter. Setting `end: 2` shows only
the first two lines. The appendix includes the whole file. Typst reads
the file without running Python.
#source(read("model.typ"), index: 1)
// demo
#import "../imports.typ": listing
#listing(read("../assets/code/transfer.py"),
  lang: "python", end: 2, caption: [Pickup count.])
// demo
