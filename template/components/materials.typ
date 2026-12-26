#import "../core/config.typ": blank
#import "../core/context.typ": settings

#let signature(from) = {
  if from == auto {
    let team = settings.get().at("team", default: "")
    if not blank(team) { [Team \# #team] }
  } else { from }
}

#let letter(to: none, date: none, subject: none, closing: [Sincerely,], from: auto, body) = context {
  set par(first-line-indent: 0pt)
  let author = signature(from)
  if not blank(date) { align(right, date) }
  if not blank(subject) { block(sticky: true, strong(subject)) }
  if not blank(to) { block(sticky: true, to) }
  body
  if not blank(closing) or not blank(author) {
    block(breakable: false, {
      if not blank(closing) { closing }
      if not blank(closing) and not blank(author) { linebreak() }
      if not blank(author) { author }
    })
  }
}

#let memo(to: none, date: none, subject: none, from: auto, body) = context {
  set par(first-line-indent: 0pt)
  let fields = ()
  for (key, value) in (([To], to), ([From], signature(from)), ([Date], date), ([Subject], subject)) {
    if not blank(value) { fields += (strong(key), value) }
  }
  if fields.len() > 0 {
    block(sticky: true, grid(columns: (auto, 1fr), gutter: 1em, row-gutter: 0.45em, ..fields))
  }
  body
}

#let note(title: none, body) = block(width: 100%)[
  #strong(if blank(title) { [Note.] } else { title }) #body
]

#let highlight(title: none, body) = context {
  let accent = settings.get().at("style", default: (accent: black,)).accent
  block(width: 100%, stroke: (left: 2pt + accent), inset: (left: 12pt, y: 4pt))[
    #if not blank(title) { strong(title); h(0.4em) }#body
  ]
}
