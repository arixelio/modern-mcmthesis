#import "../styles/theme.typ": fonts, sizes
#import "../core/config.typ": blank
#import "../core/context.typ": settings

#let frame(body, breakable: true) = context {
  let style = settings.get().at("style", default: (muted: black,))
  let edge = 0.6pt + style.muted
  block(width: 100%, breakable: breakable, inset: (y: 8pt),
    stroke: (top: edge, bottom: edge), {
      set align(left)
      body
    },
  )
}

#let algorithm(title: none, input: none, output: none, body) = figure(
  kind: "mcm-algorithm", supplement: [Algorithm], numbering: "1",
  caption: if title == none { [] } else { title },
  frame({
    if not blank(input) { block(below: 0.4em)[*Input* #input] }
    if not blank(output) { block(below: 0.4em)[*Output* #output] }
    body
  }),
)

#let listing(
  code, lang: none, start: 1, end: none, numbers: true,
  wrap: true, breakable: true, caption: none,
) = {
  let lines = code.replace("\r\n", "\n").trim("\n", at: std.end, repeat: false).split("\n")
  if end == none { end = lines.len() }
  assert(type(start) == int and type(end) == int and 1 <= start and start <= end and end <= lines.len(),
    message: "listing.start and listing.end must select existing lines (1-based, inclusive)")
  let snippet = lines.slice(start - 1, end).join("\n")
  figure(kind: "mcm-listing", supplement: [Listing], numbering: "1",
    caption: if caption == none { [] } else { caption },
    frame(breakable: breakable, {
      set par(justify: false, leading: 0.32em, spacing: 0.32em)
      set block(spacing: 0pt)
      show raw.line: line => context {
        let style = settings.get().at("style", default: (:))
        set text(font: style.at("code", default: fonts.code), size: sizes.body, hyphenate: false)
        let row = {
          show regex("\\S+"): token => {
            // Inline boxes allow line breaks within long tokens without
            // inserting extra Unicode characters into extracted source.
            if wrap and token.text.len() >= 8 {
              token.text.clusters().map(c => box(c)).join()
            } else {
              token
            }
          }
          line.body
        }
        if numbers {
          grid(columns: ((str(end).len() * 0.61 + 1) * 1em, 1fr),
            align: (right, left), column-gutter: 1em, str(start - 1 + line.number), row)
        } else { row }
      }
      raw(snippet, block: true, lang: lang, theme: none)
    }),
  )
}
