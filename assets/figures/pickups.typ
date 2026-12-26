// One common zero baseline. Label each bar so the chart works in grayscale.
#let pickups(rows) = {
  let peak = calc.max(..rows.map(row => int(row.last())))
  let cells = ()
  for row in rows {
    let total = int(row.last())
    cells += (
      [#row.first() moved],
      rect(width: total / peak * 100%, height: 10pt,
        fill: if total == peak { luma(42) } else { luma(150) }),
      strong(row.last()),
    )
  }
  grid(columns: (auto, 1fr, auto), column-gutter: 12pt, row-gutter: 7pt,
    align: left + horizon, ..cells)
}
