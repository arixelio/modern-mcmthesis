#import "../core/context.typ": settings
#import "../core/config.typ": defaults
#import "../styles/theme.typ": theme

#let statements = "mcm-statement"
#let panels = "mcm-panel"
#let count(kind) = counter(figure.where(kind: kind))
#let in-appendix = state("mcm.in-appendix", false)

#let appendix-heading(..levels) = [Appendix #numbering("A.1", ..levels)]

// Numbering callbacks normally run at the reference, which can be in a
// different chapter. Resolve the prefix at the target in both cases.
#let prefix(at) = {
  let n = counter(heading).at(at).first()
  if n != 0 {
    numbering(if in-appendix.at(at) { "A" } else { "1" }, n)
    [.]
  }
}

#let chapter-number(n) = context [#prefix(here())#n]

#let reference(it) = {
  let target = it.element
  if it.form != "normal" or target == none or target.func() != figure {
    return it
  }
  let panel = target.kind == panels
  if not panel and target.numbering != chapter-number { return it }
  let at = target.location()
  let supplement = it.supplement
  if supplement == auto { supplement = target.supplement }
  if type(supplement) == function { supplement = supplement(target) }
  let number = target.counter.at(at).first()
  link(at, {
    if supplement not in (none, []) { [#supplement~] }
    if panel {
      let parents = query(selector(figure.where(kind: image)).before(at))
      if parents.len() > 0 {
        let parent = parents.last()
        if parent.numbering == chapter-number { prefix(at) }
        str(count(image).at(at).first())
      }
      numbering("(a)", number)
    } else {
      prefix(at)
      str(number)
    }
  })
}

#let appendices(body) = context {
  let counters = (counter(heading), count(image), count(table), count(statements))
  let saved = counters.map(c => c.get())
  let prior = in-appendix.get()
  in-appendix.update(true)
  for c in counters { c.update(0) }
  {
    set heading(numbering: appendix-heading, supplement: none)
    show figure.where(kind: image): set figure(numbering: chapter-number)
    show figure.where(kind: table): set figure(numbering: chapter-number)
    body
  }
  for (c, value) in counters.zip(saved) { c.update(value) }
  in-appendix.update(prior)
}

#let statement(it) = block(width: 100%, breakable: true)[
  #set align(left)
  #strong[
    #it.supplement #it.counter.display(it.numbering)#if it.caption != none [ (#it.caption.body)].
  ]
  #it.body
]

#let academic(body) = context {
  let cfg = settings.get()
  let layout = cfg.at("layout", default: defaults.layout)
  let style = cfg.at("style", default: theme(defaults.layout))
  let chapters = layout.figure-numbering == "chapter"
  show heading.where(level: 4): set heading(numbering: none)
  show heading.where(level: 4): it => strong(it.body) + h(0.5em)
  show heading.where(level: 1): it => {
    if it.numbering != none {
      count(statements).update(0)
      if chapters or it.numbering == appendix-heading {
        count(image).update(0)
        count(table).update(0)
      }
    }
    it
  }

  show ref: reference
  show figure: set block(above: style.gap, below: style.gap)
  show figure.where(kind: table): set block(breakable: true)
  show figure.where(kind: "mcm-algorithm"): set block(breakable: true)
  show figure.where(kind: "mcm-listing"): set block(breakable: true)
  // Panel groups opt into pagination. A standalone grid can be a single chart.
  show figure.where(kind: image): it => {
    set block(breakable: true) if it.body.func() == block and it.body.at("breakable", default: false)
    it
  }
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: "mcm-algorithm"): set figure.caption(position: top)
  show figure.where(kind: "mcm-listing"): set figure.caption(position: top)
  show figure.where(kind: statements): statement
  show figure.where(kind: "mcm-assumption"): statement
  show figure.caption: it => {
    set par(justify: false)
    if it.numbering != none {
      strong({
        if it.kind != panels and it.supplement not in (none, []) { [#it.supplement~] }
        it.counter.display(it.numbering)
        if it.kind != panels { [.] }
      })
      if it.body != [] { [ ] }
    }
    it.body
  }
  set figure(gap: 0.65em)
  let pattern = if chapters { chapter-number } else { "1" }
  show figure.where(kind: image): set figure(numbering: pattern)
  show figure.where(kind: table): set figure(numbering: pattern)
  set table(
    align: (x, y) => if x == 0 { left } else { right },
    inset: 6pt,
    stroke: (x, y) => if y == 0 { (top: 0.85pt + style.accent, bottom: 0.5pt + style.muted) },
  )
  show table: it => block(breakable: true, stroke: (bottom: 0.85pt + style.accent), it)

  set raw(theme: none)
  set math.equation(numbering: if layout.equation-numbering == "all" { "(1)" })
  // Apply numbering only to the referenced labels. This keeps unreferenced
  // equations out of Typst's native counter, including forward references.
  let targets = query(ref).filter(r => r.form == "normal").map(r => r.target).dedup()
  if layout.equation-numbering == "referenced" and targets.len() > 0 {
    let labels = selector(targets.first()).or(..targets.slice(1))
    show selector(math.equation.where(block: true)).and(labels): set math.equation(numbering: "(1)")
    body
  } else {
    body
  }
}
