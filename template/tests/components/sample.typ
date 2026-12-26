#import "../../components/lib.typ": *
#import "../../core/context.typ": settings
#import "../../styles/theme.typ": theme
#let layout = (
  density: "balanced",
  font: "Libertinus Serif", heading-font: "Libertinus Serif",
  equation-numbering: sys.inputs.at("math", default: "referenced"),
  figure-numbering: sys.inputs.at("fig", default: "continuous"),
)
#settings.update((team: "0012345", layout: layout, style: theme(layout)))
#set heading(numbering: "1.1")
#set text(size: 12pt, lang: "en")
#show: academic
#if "syntax" in sys.inputs {
  listing("for x in range(19): print('Sample')  # Test", lang: "python", numbers: false)
  [#pagebreak()]
}
#outline(depth: 2)
= First
Preview @set, @pair, @east, @final, @after.

#assumption(title: [Fixed], reason: [No returns.])[Only pickups.] <fixed>
#theorem[Bound.] <bound>
#remark[Check.]
#lemma(title: [Invariant])[Mass.] <mass>
#proof[Add up.]
#notations(([Stock], ($s$, [Start], [bikes])), caption: [Symbols.]) <symbols>
#algorithm(title: [Sort], input: [List], output: [Order])[Swap.] <sort>
$ a+b $
$ a=b $ <idle>
$ x=y $ <used>
#if layout.equation-numbering != "none" [Use @used.]
#figure([Other], caption: [First.]) <other>
= Second
==== Inline
heading text
#definition[Set.] <set>
#proposition[Claim.]
#corollary[Result.]
#example[Sample.]
#if "insert" in sys.inputs { figure([Added], caption: [Added.]) }
#subfigures(
  [#subfigure(caption: [West])[W] <west>],
  [#subfigure[E] <east>],
  caption: [Pair.],
) <pair>
#data-table(csv("results.csv"), precision: 2, highlight: (2,),
  caption: [Values.], note: [Simulated.], source: [Fixture.]) <results>
#listing(read("long_line.py"), lang: "python", start: 2, end: 3, caption: [Extract.]) <code>
#note[Check units.]
#highlight[Done.]
#letter(to: [Dear Mayor,])[Thank you.]
#memo(subject: [Plan], to: "", date: [  ])[Recommendation.]
#appendices[
  = Data <data>
  #figure([Chart], caption: [Count.]) <chart>
  #figure(table(columns: 2, [Key], [Count], [Sample], [1]), caption: [Record.]) <record>
  = Details <details>
  #figure([Extra], caption: [Final.]) <final>
]
#lemma[Resumed.] <after>
= Third
#figure([End], caption: [End.]) <end>
See @fixed, @bound, @mass, @set, @symbols, @sort.

Compare @pair, @west, @east, @results, @code, @other, @end.

Appendix links @data, @chart, @record, @details, @final.
