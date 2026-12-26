#import "../core/config.typ": blank
#import "numbering.typ": count, panels

#let subfigure(caption: none, body) = figure(
  kind: panels, supplement: [Figure], numbering: "(a)", outlined: false,
  caption: if caption == none { [] } else { caption },
  body,
)

#let subfigures(columns: 2, gutter: 1em, caption: none, ..items) = {
  assert(type(columns) == int and columns > 0, message: "subfigures.columns must be positive")
  assert(items.pos().len() > 0, message: "subfigures needs at least one panel")
  let cells = items.pos()
  cells.first() = count(panels).update(0) + cells.first()
  figure(kind: image, caption: caption,
    block(breakable: true, grid(columns: (1fr,) * columns, gutter: gutter, align: center, ..cells)),
  )
}

#let table-figure(body, caption, breakable, note: none, source: none) = figure(
  kind: table, caption: caption,
  block(width: 100%, breakable: breakable, {
    set align(left)
    set par(justify: false)
    body
    if not blank(note) { block(above: 0.5em)[_Note._ #note] }
    if not blank(source) { block(above: 0.5em)[_Source._ #source] }
  }),
)

#let notations(rows, caption: none, header: auto, repeat: true, breakable: true) = {
  let values = rows.filter(r => type(r) == array)
  assert(values.len() > 0 and values.all(r => r.len() in (2, 3)),
    message: "notations needs rows of two or three cells")
  let size = if values.any(r => r.len() == 3) { 3 } else { 2 }
  if header == auto { header = ([Symbol], [Meaning], [Unit]).slice(0, size) }
  let cells = ()
  if header != none {
    assert(header.len() == size, message: "notations.header must match the number of columns")
    cells.push(table.header(repeat: repeat, ..header.map(h => strong(h))))
  }
  for row in rows {
    if type(row) == array {
      cells += row + ([],) * (size - row.len())
    } else {
      cells.push(table.cell(colspan: size, align: left, strong(row)))
    }
  }
  table-figure(table(
    columns: (auto, 1fr, auto).slice(0, size), align: (left, left, right).slice(0, size),
    ..cells,
  ), caption, breakable)
}

// Preserve identifiers and text cells. Round plain decimal values without
// passing through a binary floating-point representation.
#let format-cell(value, digits) = {
  let s = str(value)
  if digits == none or not s.contains(regex("^[+-]?[0-9]+(\\.[0-9]+)?$")) { return s }
  let rounded = str(calc.round(decimal(s), digits: digits))
  if digits == 0 { return rounded }
  let parts = rounded.split(".")
  let fraction = parts.at(1, default: "")
  parts.first() + "." + fraction + "0" * (digits - fraction.len())
}

#let data-table(
  rows, caption: none, precision: none, align: auto, header: true, repeat: true,
  note: none, source: none, highlight: (), breakable: true,
) = {
  assert(rows.len() > 0 and rows.first().len() > 0, message: "data-table needs CSV rows")
  let width = rows.first().len()
  assert(rows.all(row => row.len() == width), message: "data-table rows must have equal lengths")
  assert(precision == none or (type(precision) == int and precision >= 0 and precision <= 28),
    message: "data-table.precision must be an integer between 0 and 28")
  let cells = ()
  if header {
    cells.push(table.header(repeat: repeat, ..rows.first().map(h => strong(str(h)))))
    rows = rows.slice(1)
  }
  for (i, row) in rows.enumerate(start: 1) {
    for value in row {
      let cell = format-cell(value, precision)
      cells.push(if i in highlight { strong(cell) } else { cell })
    }
  }
  if align == auto { align = (x, y) => if x == 0 { left } else { right } }
  table-figure(
    table(columns: (1fr,) * width, align: align, ..cells),
    caption, breakable, note: note, source: source,
  )
}
