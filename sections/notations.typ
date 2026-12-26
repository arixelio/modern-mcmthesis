#import "../template/guide.typ": source

= Notation and equations

// Standalone previews have no template to number equations.
#show: body => context {
  set math.equation(numbering: "(1)") if query(<mcm-summary-end>).len() == 0
  body
}

Use `$x$` for inline math. Give `notations` a sequence of rows, each
containing a symbol, meaning and unit. Supply two cells per row to omit units.
#source(read("notations.typ"))
// demo
#import "../imports.typ": notations
#notations((
  ($x$, [Transfer from West to East], [bikes]),
  ($S(x)$, [Successful pickups], [riders]),
), caption: [Decision and outcome.]) <symbols>
// demo

== Cross-references

A space inside each dollar sign creates display math. By default, only equations
you reference receive a number. Set `layout.equation-numbering`
to `"all"` in `config.typ` to number every display.
#source(read("notations.typ"), index: 1)
// demo
$ S(x) = min(6+x, 9) + min(6-x, 3) $ <served>

In @served, the two terms count pickups at East
and West, using the symbols in @symbols.
// demo

For example, when $x=3$, East has nine bikes and West has three.
Both stations meet demand, so $S(3)=12$.
