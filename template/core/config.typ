#import "../styles/theme.typ": fonts
#import "../contest/rules/2027.typ": rules

#let defaults = (
  contest: (year: rules.year, team: "", problem: ""),
  paper: (title: none, keywords: ()),
  layout: (
    paper-size: "us-letter",
    density: "balanced",
    show-title: true,
    show-keywords: true,
    show-outline: true,
    outline-depth: 2,
    font: fonts.body,
    heading-font: fonts.heading,
    equation-numbering: "referenced",
    figure-numbering: "continuous",
  ),
)

#let merge(group, values) = {
  assert(type(values) == dictionary, message: group + " must be a dictionary")
  let base = defaults.at(group)
  for (key, value) in values {
    let path = group + "." + key
    assert(key in base, message: "Unknown option " + path)
    if group == "paper" and key == "title" {
      assert(value == none or type(value) in (content, str), message: path + " must be text or content")
    } else {
      assert(type(value) == type(base.at(key)), message: path + " must be " + str(type(base.at(key))))
    }
  }
  base + values
}

// An included file containing only comments can still produce space elements.
#let blank(value) = {
  if value == none { return true }
  if type(value) == str { return value.trim() == "" }
  if value.has("children") { return value.children.all(blank) }
  if value.func() == text { return value.text.trim() == "" }
  value == [ ] or value.func() == parbreak or value.func() == linebreak
}

#let resolve(mode, contest, paper, layout, summary) = {
  let mode = sys.inputs.at("mode", default: mode)
  assert(mode in ("draft", "contest"), message: "mode must be draft or contest")
  let contest = merge("contest", contest)
  let paper = merge("paper", paper)
  let layout = merge("layout", layout)
  assert(layout.paper-size in ("us-letter", "a4"), message: "layout.paper-size must be us-letter or a4")
  assert(layout.density in ("relaxed", "balanced", "compact"),
    message: "layout.density must be relaxed, balanced or compact")
  assert(layout.outline-depth in (1, 2, 3), message: "layout.outline-depth must be 1, 2 or 3")
  assert(layout.equation-numbering in ("referenced", "all", "none"),
    message: "layout.equation-numbering must be referenced, all or none")
  assert(layout.figure-numbering in ("continuous", "chapter"),
    message: "layout.figure-numbering must be continuous or chapter")
  assert(paper.keywords.all(k => type(k) == str and k.trim() != ""),
    message: "paper.keywords must contain nonempty strings")
  assert(summary == none or type(summary) in (content, str), message: "summary must be text or content")

  let issues = ()
  if contest.year != rules.year { issues.push("contest.year must be 2027") }
  if not contest.team.contains(regex("^[0-9]+$")) { issues.push("contest.team must contain digits only") }
  if contest.problem not in rules.problems { issues.push("contest.problem must be A to F") }
  if blank(summary) {
    issues.push("summary is missing")
  }
  if mode == "contest" and issues.len() > 0 { panic(issues.join(" / ")) }
  (mode: mode, contest: contest, paper: paper, layout: layout, issues: issues)
}
