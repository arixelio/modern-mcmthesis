#import "../../lib.typ": mcm, ai-cite, ai-references
#let case = sys.inputs.at("case", default: "ai")
#let pages = int(sys.inputs.at("pages", default: "25"))
#let first = (id: "proof", name: [Demo Editor], version: [v1], purpose: [Proofreading],
  queries: ((input: [Correct bikes is], output: [bikes are]),))
#let second = (id: "lang", name: [Example Translator], version: [v2], purpose: [Translation],
  body: [We translated the draft. #pagebreak() End of report.])
#let tools = if case in ("plain", "unknown") { () } else if case == "duplicate" {
  (first, first)
} else if case == "invalid" { ((..first, queries: ()),) } else { (first, second) }

#show: mcm.with(
  contest: (team: "0076543", problem: "C"),
  paper: (title: [A Sensitivity Study]),
  layout: (show-outline: false, paper-size: sys.inputs.at("size", default: "us-letter")),
  mode: "contest", ai-report: tools, summary: [Our test uses synthetic inputs.],
)

#for n in range(2, pages + 1) {
  if n > 2 { pagebreak() }
  [Solution page #n.]
}
#if case == "unknown" [#ai-cite("other")]
#if tools.len() > 0 {
  [We checked grammar #ai-cite("proof").]
  if case != "uncited" [We translated the draft #ai-cite("lang").]
  if case != "missing" { ai-references() }
  if case == "double" { ai-references() }
}
#if case == "break" { pagebreak() }
