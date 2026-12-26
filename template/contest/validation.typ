#import "../core/config.typ": rules-for

// Page N starts the report, so N-1 is the solution length even if the
// preceding paragraph or bibliography has already forced a page break.
#let solution-pages() = {
  let report = query(<mcm-ai-start>)
  if report.len() == 0 { counter(page).final().first() }
  else { report.first().location().page() - 1 }
}

#let issues-for(config, tools) = {
  let rules = rules-for(config.contest.year)
  let issues = config.issues
  let summary = query(<mcm-summary-end>)
  if summary.len() > 0 and summary.first().location().page() > rules.summary-pages {
    issues.push("Keep the summary to 1 page (currently " + str(summary.first().location().page()) + ").")
  }
  let n = solution-pages()
  if n > rules.solution-pages {
    issues.push("Solution: " + str(n) + " pages, " + str(n - rules.solution-pages)
      + " over the " + str(rules.solution-pages) + "-page limit including contents, references and appendices.")
  }
  if tools.len() > 0 {
    let refs = query(<mcm-ai-refs>)
    if refs.len() != 1 or refs.first().location().page() > n {
      issues.push("Place ai-references() once in the solution.")
    }
    let used = query(<mcm-ai-cite>).filter(c => c.location().page() <= n).map(c => c.value).flatten()
    for tool in tools {
      if tool.id not in used { issues.push("Missing AI citation for " + tool.id) }
    }
  }
  issues
}
