// Tutorial only. Remove these helpers with the sample chapters.
#let code(src, lang: "typ") = block(
  width: 100%, breakable: false, fill: luma(246), inset: (x: 10pt, y: 8pt),
  stroke: (left: 1.5pt + luma(110)), above: 10pt, below: 10pt,
  {
    set par(leading: 0.32em, justify: false)
    show raw: set text(size: 10.5pt)
    raw(src.trim(), lang: lang, block: true)
  },
)

// Show the exact code rendered between two markers in this chapter.
#let source(src, index: 0) = {
  let parts = src.split("// demo")
  code(parts.at(2 * index + 1))
}
