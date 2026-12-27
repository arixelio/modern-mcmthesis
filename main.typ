#import "imports.typ": mcm, ai-references
#import "config.typ": config
#import "sections/ai-report.typ": tools

#show: mcm.with(
  ..config,
  summary: include "sections/summary.typ",
  ai-report: tools,
)

#include "sections/introduction.typ"
#include "sections/assumptions.typ"
#include "sections/notations.typ"
#pagebreak(weak: true)
#include "sections/model.typ"
#include "sections/results.typ"
#pagebreak(weak: true)
#include "sections/sensitivity.typ"
#include "sections/evaluation.typ"
#include "sections/conclusion.typ"

#bibliography("references.bib", style: "ieee")
#ai-references()
