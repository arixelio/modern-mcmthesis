= Results and verification

#let missed(x, d) = 40 - calc.min(12 + x, d) - calc.min(28 - x, 40 - d)
#let worst(x) = calc.max(..range(14, 27).map(d => missed(x, d)))
#let loads = range(11)
#let best = calc.min(..loads.map(worst))

@outcomes compares three transfers. The two extreme demand splits determine the guarantee. The central split shows how many requests the same plans miss on a balanced morning.

#figure(
  table(
    columns: 5, align: center, stroke: none,
    table.hline(),
    table.header([*Bikes moved*], [$d=14$], [$d=20$], [$d=26$], [*Guaranteed service*]),
    table.hline(stroke: 0.5pt),
    ..(0, 8, 10).map(x => (
      str(x), str(missed(x, 14)), str(missed(x, 20)), str(missed(x, 26)),
      str(int(100 * (40 - worst(x)) / 40)) + "%",
    )).flatten(),
    table.hline(),
  ),
  caption: [Missed pickups by demand at A and minimum share served.],
) <outcomes>

== Exhaustive check

We checked the solution in @model by counting pickups directly. For each of the 11 truck loads and 13 demand splits, we added the smaller of stock and demand at each station. Across these 143 cases, the minimum number served reached its unique maximum at eight bicycles moved. The adjacent loads of seven and nine both guaranteed 33 pickups.

@profile shows why a full truck performs worse. Once the transfer exceeds eight, the loss at B in the low-demand scenario for A determines the guarantee.

#figure(
  grid(
    columns: (auto,) + (1fr,) * 11,
    align: center + bottom, row-gutter: 4pt,
    [Missed],
    ..loads.map(x => {
      let missed = worst(x)
      stack(dir: ttb, spacing: 3pt, str(missed),
        rect(width: 14pt, height: missed * 3pt,
          fill: if missed == best { black } else { luma(155) }))
    }),
    [Moved], ..loads.map(str),
  ),
  caption: [Worst-case missed pickups for each truck load. The best load is marked in black.],
) <profile>
