// Replace the example values. Keep the team number in quotes.
#let config = (
  mode: "contest",
  contest: (
    year: 2027,
    team: "0012345",
    problem: "A",
  ),
  paper: (
    title: [Bicycle Allocation Under Uncertain Morning Demand],
    keywords: ("bike sharing", "robust optimization", "inventory allocation"),
  ),
  layout: (
    paper-size: "us-letter", // or "a4"
    density: "balanced", // "relaxed" / "balanced" / "compact"
    first-line-indent: 1.5em, // 0pt for flush-left paragraphs
    show-title: true,
    show-keywords: true,
    show-outline: true,
    outline-depth: 2,
    equation-numbering: "referenced", // "all" / "none"
    figure-numbering: "continuous", // or "chapter"
    // Font family names from `typst fonts`. Use a tuple for fallbacks.
    fonts: (
      body: "STIX Two Text",
      heading: "STIX Two Text",
      contents: "STIX Two Text",
      header: "Liberation Sans",
      code: "Liberation Mono",
      math: "STIX Two Math",
    ),
  ),
)
