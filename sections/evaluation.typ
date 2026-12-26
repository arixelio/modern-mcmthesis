#import "../template/guide.typ": source

= Plotting results

Wrap the chart in `figure` to add a caption and label. The plotting
function lives in `assets/figures/pickups.typ`. Skip the header with
`slice(1)` so the chart and table share the same observations.
#source(read("evaluation.typ"))
// demo
#import "../assets/figures/pickups.typ": pickups
#let rows = csv("../assets/tables/transfers.csv")
#figure(
  pickups(rows.slice(1)), kind: image,
  caption: [Successful pickups out of 12 requests.],
) <pickups>
// demo

The longest bar in @pickups corresponds to three bikes. To use your own
plot, save it under `assets/figures/` and replace the call to `pickups`
with `image("../assets/figures/map.png", width: 80%)`.

== A change in demand

#source(read("evaluation.typ"), index: 1)
// demo
#import "../imports.typ": highlight
#highlight(title: [What if demand shifts?])[
  With eight riders at East and four at West,
  moving two bikes serves all twelve.
]
// demo

One rider switching from East to West cuts the optimal transfer from three bikes to two.
