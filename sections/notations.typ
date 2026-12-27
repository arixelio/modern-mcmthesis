== Notation

All counts in @symbols are integers. Station B holds $40-s$ bicycles and receives $40-d$ requests.

#figure(
  table(
    columns: (auto, 1fr, auto), align: (center, left, left), stroke: none,
    table.hline(),
    table.header([*Symbol*], [*Definition*], [*Range or unit*]),
    table.hline(stroke: 0.5pt),
    [$x$], [Bicycles moved from B to A], [0 to 10],
    [$s$], [Stock at A after transfer, $12+x$], [Bicycles],
    [$d$], [Pickup requests at A], [14 to 26],
    [$L(x,d)$], [Total unserved requests], [Riders],
    [$W(x)$], [Largest shortage over all demand splits], [Riders],
    table.hline(),
  ),
  caption: [Decision, demand and performance measures.],
) <symbols>
