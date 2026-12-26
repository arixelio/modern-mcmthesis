#import "../imports.typ": appendices
#import "../template/guide.typ": source, code

#pagebreak(weak: true)
#appendices[
  = Reproducing the results

  Start each appendix with a top-level heading inside the same
  `#appendices[...]` in `sections/appendix.typ`. Here `listing`
  reads a complete file and shows line numbers by default.
  #source(read("appendix.typ"))
  // demo
  #import "../imports.typ": listing
  #listing(read("../assets/code/transfer.py"),
    lang: "python", caption: [Enumerate the five plans.])
  // demo

  With Python 3, run the following command at the project root. The first
  column gives the number moved. Compare the second column with the
  `Served` values in `assets/tables/transfers.csv`.
  #code("python3 assets/code/transfer.py", lang: "sh")
  #code("0 9\n1 10\n2 11\n3 12\n4 11", lang: none)
]
