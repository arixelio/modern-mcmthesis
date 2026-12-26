#import "../template/guide.typ": source, code

= From CSV to a table

Each row of `assets/tables/transfers.csv` gives the transfer size,
pickups at East and West, and total pickups.
#code(read("../assets/tables/transfers.csv"), lang: "csv")

Pass the cells from `csv` to `data-table`. It takes the first row as a
header. Data rows count from one, so `(4,)` highlights the three-bike plan.
Keep the comma in a single-item array.
#source(read("sensitivity.typ"))
// demo
#import "../imports.typ": data-table
#data-table(csv("../assets/tables/transfers.csv"),
  caption: [Pickups by transfer size.],
  highlight: (4,), source: [Simulated demand.],
)
// demo

Compare the last two rows of the table. Moving a fourth bike serves no
additional rider at East and costs West one pickup.
