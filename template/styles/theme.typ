#let densities = (
  relaxed:  (margin: 1in,   leading: 0.75em, spacing: 1.25em, above: 1.6em, gap: 1.2em),
  balanced: (margin: 1in,   leading: 0.62em, spacing: 1.02em, above: 1.3em, gap: 1.0em),
  compact:  (margin: 0.8in, leading: 0.38em, spacing: 0.58em, above: 0.75em, gap: 0.8em),
)

#let fonts = (body: "Libertinus Serif", heading: "Libertinus Serif",
  contents: "Libertinus Serif", header: "DejaVu Sans Mono", code: "DejaVu Sans Mono", math: "New Computer Modern Math")
#let sizes = (body: 12pt, title: 20pt, chapter: 16pt, section: 14pt,
  subsection: 12pt, problem: 20pt, team: 20pt)

#let theme(layout) = (
  ..densities.at(layout.density),
  sizes: sizes,
  ..(fonts + (contents: layout.fonts.at("heading", default: fonts.heading)) + layout.fonts),
  ink: rgb("1a1a1a"),
  accent: black,
  muted: rgb("404040"),
  rule: black,
)
