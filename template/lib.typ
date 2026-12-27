#import "styles/theme.typ": fonts, sizes
#import "components/lib.typ": (
  assumption, theorem, lemma, definition, proposition, corollary, example, remark, proof,
  notations, data-table, subfigures, subfigure, algorithm, listing, appendices,
  letter, memo, note, highlight,
)
#import "contest/ai-report.typ": ai-cite, ai-references

// Apply once with #show: mcm.with(..config, summary: ...).
#let mcm(
  mode: "draft",
  contest: (:),
  paper: (:),
  layout: (:),
  summary: none,
  ai-report: (),
  ai-title: [Report on Use of AI],
  body,
) = {
  import "core/config.typ": resolve
  import "styles/theme.typ": theme
  import "layout/front.typ": sheet, contents
  import "layout/page.typ": header, check-front
  import "core/context.typ": settings
  import "contest/ai-report.typ": report, validate-tools
  import "components/lib.typ": academic
  let cfg = resolve(mode, contest, paper, layout, summary)
  let style = theme(cfg.layout)
  validate-tools(ai-report)

  set document(title: cfg.paper.title, author: ())
  set page(
    paper: cfg.layout.paper-size,
    margin: style.margin,
    header-ascent: 32%,
    header: header(cfg.contest.team, style),
    footer: check-front(cfg, style, ai-report),
  )
  set text(font: style.body, lang: "en", size: sizes.body, fill: style.ink, hyphenate: true)
  set par(justify: true, leading: style.leading, spacing: style.spacing)
  set heading(numbering: "1.1")
  set bibliography(title: [References])
  show heading: set text(font: style.heading, weight: "bold", hyphenate: false)
  show heading: set par(justify: false, linebreaks: "optimized")
  show heading: set block(above: style.above, below: 0.73em)
  show heading.where(level: 1): set text(size: sizes.chapter, fill: style.accent)
  show heading.where(level: 2): set text(size: sizes.section)
  show heading.where(level: 3): set text(size: sizes.subsection)
  show math.equation: set text(font: fonts.math)
  show raw: set text(font: fonts.code, size: sizes.body)
  show footnote.entry: set text(size: sizes.body)

  // Indent prose even after headings and figures. Keep the wider spacing
  // around blocks and leave structured content in its own alignment.
  let prose(content) = {
    let indent = cfg.layout.first-line-indent
    set block(spacing: style.spacing)
    set par(
      first-line-indent: (amount: indent, all: true),
      spacing: if indent == 0pt { style.spacing } else { style.leading + 0.12em },
    )
    let structured = selector(heading).or(
      figure, table, list, enum, terms, bibliography, footnote.entry,
      raw.where(block: true), quote.where(block: true),
    )
    show structured: set par(first-line-indent: 0pt)
    content
  }
  settings.update((team: cfg.contest.team, style: style, layout: cfg.layout, tools: ai-report))
  show: academic
  sheet(cfg, style, prose(summary))
  pagebreak(weak: true)
  if cfg.layout.show-outline {
    contents(style, cfg.layout.outline-depth)
    pagebreak(weak: true)
  }
  prose(body)
  report(ai-report, ai-title)
}
