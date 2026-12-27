#import "../contest/validation.typ": solution-pages, issues-for
#import "../styles/theme.typ": fonts

#let header(team, style) = context {
  let n = counter(page).get().first()
  if n > 1 {
    set text(font: fonts.header, fill: style.accent, size: style.sizes.body,
      tracking: -0.06em, spacing: 0.35em)
    let total = solution-pages()
    block(width: 100%, inset: (bottom: 4pt), stroke: (bottom: 0.4pt + style.rule),
      grid(columns: (1fr, auto),
        [Team #team],
        [Page #n#if n <= total [ of #total]],
      ),
    )
  }
}

// A footer does not consume body space, so warnings cannot push the sheet onto page 2.
#let check-front(config, style, tools) = context {
  if counter(page).get().first() == 1 {
    let issues = issues-for(config, tools)
    if issues.len() > 0 {
      if config.mode == "contest" { panic(issues.join(" / ")) }
      set text(font: style.heading, fill: style.muted)
      [*Draft* #h(4pt) #issues.first()#if issues.len() > 1 [ (+#(issues.len()-1))]]
    }
  }
}
