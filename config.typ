// Replace the example values. Keep the team number in quotes.
#let config = (
  mode: "draft",
  contest: (
    year: 2027,
    team: "0012345",
    problem: "A",
  ),
  paper: (
    title: [Typst for MCM/ICM],
    keywords: ("Typst", "MCM/ICM", "bike sharing"),
  ),
  layout: (
    paper-size: "us-letter", // or "a4"
    density: "balanced", // "relaxed" / "balanced" / "compact"
    show-title: true,
    show-keywords: true,
    show-outline: true,
    outline-depth: 2,
    equation-numbering: "referenced", // "all" / "none"
    figure-numbering: "continuous", // or "chapter"
    // Optional sans-serif headings with a local font.
    // heading-font: "Liberation Sans",
  ),
)
