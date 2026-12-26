#import "../core/context.typ": settings
#import "../core/config.typ": blank

#let required(record, key, id) = {
  let value = record.at(key, default: none)
  assert(type(value) in (str, content) and not blank(value),
    message: "AI record " + id + " requires " + key)
}

// Structural errors are independent of pagination. Catch them before typesetting.
#let validate-tools(tools) = {
  assert(type(tools) == array, message: "ai-report must be an array")
  let ids = ()
  for tool in tools {
    assert(type(tool) == dictionary, message: "Each AI tool must be a dictionary")
    let id = tool.at("id", default: "")
    assert(type(id) == str and id.trim() != "", message: "AI tool id must be a nonempty string")
    assert(id not in ids, message: "Duplicate AI tool id: " + id)
    ids.push(id)
    for key in ("name", "version", "purpose") { required(tool, key, id) }
    if "queries" in tool {
      assert(type(tool.queries) == array and tool.queries.len() > 0,
        message: "AI record " + id + " requires nonempty queries")
      for q in tool.queries {
        assert(type(q) == dictionary, message: "Invalid query in " + id)
        required(q, "input", id)
        required(q, "output", id)
      }
    }
    if "queries" not in tool or "body" in tool { required(tool, "body", id) }
  }
}

#let tool-label(id) = label("mcm-ai-entry-" + id)

#let ai-cite(..keys) = context {
  let ids = keys.pos()
  assert(ids.len() > 0 and keys.named().len() == 0, message: "ai-cite expects tool ids")
  let tools = settings.get().tools
  let markers = ids.map(id => {
    let i = tools.position(tool => tool.id == id)
    assert(i != none, message: "Unknown AI tool: " + str(id))
    link(tool-label(id), str(i + 1))
  })
  [#metadata(ids) <mcm-ai-cite>\[AI: #markers.join(", ")\]]
}

#let ai-references() = context {
  let tools = settings.get().tools
  if tools.len() > 0 {
    [#metadata(true) <mcm-ai-refs>]
    heading(level: 2, outlined: false, numbering: none)[AI tools]
    for (i, tool) in tools.enumerate() {
      grid(columns: (3.7em, 1fr), gutter: 4pt,
        link(tool-label(tool.id))[\[AI: #str(i+1)\]],
        [#tool.name (#tool.version). #tool.purpose],
      )
    }
  }
}

#let report(tools, title) = {
  if tools.len() == 0 { return }
  pagebreak(weak: true)
  // Query this marker instead of relying on the title or a manual end label.
  [#metadata(true) <mcm-ai-start>]
  set heading(numbering: none, outlined: false)
  set par(spacing: 0.65em, leading: 0.48em, justify: false)
  heading(level: 1, title)
  for (i, tool) in tools.enumerate() {
    [#heading(level: 2)[#str(i+1). #tool.name (#tool.version)] #tool-label(tool.id)]
    [*Purpose* #h(0.4em) #tool.purpose]
    parbreak()
    for (n, q) in tool.at("queries", default: ()).enumerate() {
      block(sticky: true)[*Query #str(n+1)*]
      q.input
      parbreak()
      block(sticky: true)[*Output #str(n+1)*]
      q.output
      parbreak()
    }
    if "body" in tool { tool.body; parbreak() }
  }
}
