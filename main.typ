#import "imports.typ": mcm, ai-references
#import "config.typ": config
#import "sections/ai-report.typ": tools

#show: mcm.with(
  ..config,
  summary: include "sections/summary.typ",
  ai-report: tools,
)

// Replace the tutorial one chapter at a time.
#include "sections/introduction.typ"
#include "sections/assumptions.typ"
#include "sections/notations.typ"
#include "sections/model.typ"
#include "sections/sensitivity.typ"
#include "sections/evaluation.typ"
#include "sections/conclusion.typ"

// Optional correspondence.
// #include "sections/memo.typ"
// #include "sections/letter.typ"

#bibliography("references.bib", style: "ieee")
#ai-references()
#include "sections/appendix.typ"
