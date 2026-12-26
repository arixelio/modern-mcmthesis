#import "../contest/validation.typ": solution-pages

#let sheet(config, style, summary) = {
  let (team, problem, year) = config.contest
  let (title, keywords) = config.paper
  {
    set text(font: style.heading, fill: style.accent, hyphenate: false)
    set par(justify: false)
    grid(
      columns: (1fr, 1fr, 1fr), align: center + top,
      [*Problem Chosen* #v(6pt) #text(style.sizes.problem, weight: "bold", problem)],
      [*#year* \ *MCM/ICM* \ *Summary Sheet*],
      [*Team Control Number* #v(2pt) #text(style.sizes.team, weight: "bold", team) \
       Page 1 of #context solution-pages()],
    )
  }
  v(4pt)
  line(length: 100%, stroke: 1pt + style.accent)
  v(14pt)
  if config.layout.show-title and title not in (none, [], "") {
    align(center, {
      set par(justify: false)
      text(font: style.heading, fill: style.accent, size: style.sizes.title, weight: "bold", hyphenate: false, title)
    })
    v(5pt)
  }
  align(center, text(font: style.heading, style.sizes.section, weight: "bold")[Summary])
  v(3pt)
  summary
  if config.layout.show-keywords and keywords.len() > 0 {
    v(7pt)
    [*Keywords* #h(5pt) #keywords.join(", ")]
  }
  // The marker follows the keywords so every part of the sheet counts.
  [#metadata("summary-end") <mcm-summary-end>]
}

#let contents(style, depth) = {
  align(center, text(font: style.heading, size: style.sizes.chapter, weight: "bold", fill: style.accent)[Contents])
  v(6pt)
  set outline.entry(fill: repeat(gap: 0.3em, text(fill: style.muted, weight: "regular")[.]))
  show outline.entry.where(level: 1): set text(weight: "bold", fill: style.accent)
  show outline.entry.where(level: 1): set block(above: style.above)
  show outline.entry.where(level: 2): set block(above: style.leading)
  outline(title: none, depth: depth, indent: 1.6em)
}
