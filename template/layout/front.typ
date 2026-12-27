#let sheet(config, style, summary) = {
  let (team, problem, year) = config.contest
  let (title, keywords) = config.paper
  // The sheet starts in the space reserved for running headers on later pages.
  v(43pt - style.margin)
  {
    set text(font: style.heading, fill: style.accent, hyphenate: false)
    set par(justify: false, leading: 0.54em)
    block(width: 100%, inset: (bottom: 8pt), stroke: (bottom: 1.5pt + style.rule),
      above: 0pt, below: 14pt,
      grid(
        columns: (1fr, 1fr, 1fr), align: center + top,
        grid(row-gutter: 9pt, [*Problem Chosen*], text(style.sizes.problem, problem)),
        [*#year* \ *MCM/ICM* \ *Summary Sheet*],
        grid(row-gutter: 9pt, [*Team Control Number*], text(style.sizes.team, team)),
      ),
    )
  }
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
  align(center, text(font: style.contents, size: style.sizes.chapter, weight: "bold", fill: style.accent)[Contents])
  v(6pt)
  set outline.entry(fill: repeat(gap: 0.3em, text(fill: style.muted, weight: "regular")[.]))
  show outline.entry.where(level: 1): set text(weight: "bold", fill: style.accent)
  show outline.entry.where(level: 1): set block(above: style.above)
  show outline.entry.where(level: 2): set block(above: style.leading)
  outline(title: none, depth: depth, indent: 1.6em)
}
