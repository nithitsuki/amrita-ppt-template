#let default-color = rgb("#A4123F")


#let layouts = (
  "small": ("height": 9cm, "space": 1.4cm),
  "medium": ("height": 10.5cm, "space": 1.6cm),
  "large": ("height": 12cm, "space": 1.8cm),
)
#let layout-space = state("space", v(-0.8cm))

#let title-slide(
  content,
  title: none,
  subtitle: none,
  date: none,
  authors: (),
  affiliations: (),
  event: none,
  layout: "medium",
  ratio: 4 / 3,
  title-color: default-color,
  team-logo: none,
) = {
  let (height, space) = layouts.at(layout)
  set page(
    header: place(dx: -2em, dy: 0em, rect(
      fill: white,
      width: 200%,
      height: 1.2em,
    )),
    footer: place(dx: -2em, dy: -0.5em, rect(
      fill: white,
      width: 100% + space,
      height: 3em,
      inset: (x: 1em, y: 0.35em),
    )[
      #set text(fill: white)
      // Event/Conference name and Date inline
      #if event != none or date != none {
        box(width: 100%)[
          #if event != none {
            text(0.9em, fill: default-color, weight: "bold", event)
          }
          #h(1fr)
          #if date != none {
            place(right + horizon, text(0.9em, fill: default-color, date))
          }
        ]
      }
    ]),
    fill: default-color,
    margin: (left: 1.25em, right: 1.25em, top: 3em, bottom: 1em),
  )
  place(bottom + right, dy: -0.7em, image("amrita-logo.svg", width: 13em))
  if team-logo != none {
    place(bottom + left, dy: -0.7em, dx: -0em, team-logo)
  }
  set align(left + horizon)
  context layout-space.get()
  place(dy: 5em, content)
  pagebreak(weak: true)
}

#let slides(
  content,
  title: none,
  subtitle: none,
  date: none,
  authors: (),
  affiliations: (),
  event: none,
  layout: "medium",
  ratio: 4 / 3,
  title-color: default-color,
  team-logo: none,
) = {
  // Parsing
  if layout not in layouts {
    panic("Unknown layout " + layout)
  }
  let (height, space) = layouts.at(layout)
  let width = ratio * height
  layout-space.update(v(-space / 2))

  // Colors
  if title-color == none {
    title-color = default-color
  }

  // Setup
  if title != none {
    // Extract author names for document metadata
    let author-names = if type(authors) == str {
      authors
    } else if type(authors) == array and authors.len() > 0 {
      if type(authors.at(0)) == str {
        authors.join(", ")
      } else {
        authors.map(a => a.name).join(", ")
      }
    } else {
      ""
    }
    set document(title: title, author: author-names)
  }
  set page(
    width: width,
    height: height,
    header: context {
      let margin = 0.5 * space
      let page = here().page()
      let headings = query(selector(heading.where(level: 2)))
      let heading = headings.rev().find(x => x.location().page() <= page)
      // Top colored bar (similar to footer)
      place(
        top + left,
        dx: -1.6 * margin,
        dy: 0em,
        rect(
          fill: default-color,
          width: 100% + 3.2 * margin,
          height: 1.2em,
        ),
      )
      if heading != none {
        set align(top)
        set text(1.4em, weight: "bold", fill: title-color)
        v(space / 2)
        block(
          heading.body
            + if not heading.location().page() == page [
              #{ numbering("(i)", page - heading.location().page() + 1) }
            ],
        )
      }
    },
    header-ascent: 0%,
    footer: context {
      let margin = 0.5 * space
      place(
        bottom + left,
        dx: -1.6 * margin,
        dy: 0em,
        rect(
          fill: default-color,
          width: 100% + 3.2 * margin,
          height: 1.4em,
          inset: (x: 0.5em, top: -1em, bottom: 0.65em),
        )[
          #set text(0.7em, fill: white)
          #box(width: 100%)[
            #align(horizon)[
              #place(left + horizon, context counter(page).display("1/1", both: false))
              #h(1fr)
              #place(right + horizon, image("amrita-logo.svg", width: 6em))

            ]
          ]
        ],
      )
    },
  )
  set outline(target: heading.where(level: 1), title: none)
  set bibliography(title: none)

  // Rules
  show heading.where(level: 1): x => {
    set page(header: context {
      let margin = 0.5 * space
      // Top colored bar only (no text)
      place(
        top + left,
        dx: -1.6 * margin,
        dy: 0em,
        rect(
          fill: default-color,
          width: 100% + 3.2 * margin,
          height: 1.2em,
        ),
      )
    })
    set align(center + horizon)
    set text(1.2em, weight: "bold", fill: title-color)
    v(-space / 2)
    x.body
  }
  show heading.where(level: 2): it => {
    pagebreak(weak: true)
    v(0.5em)
  }
  show heading: set text(1.1em, fill: title-color)

  // Title
  if title != none {
    // Convert simple string authors to array
    if type(authors) == str {
      authors = ((name: authors),)
    } else if type(authors) == array and authors.len() > 0 and type(authors.at(0)) == str {
      // Convert array of strings to array of dictionaries
      authors = authors.map(a => (name: a))
    }

    title-slide(team-logo: team-logo, event: event, date: date)[
      // Big white title
      #v(0.5em, weak: false)
      #text(2.0em, weight: "bold", fill: white, title)
      #v(1em, weak: true)

      // Darker subtitle
      #if subtitle != none {
        text(1.2em, fill: white.darken(90%), subtitle)
        v(1em, weak: true)
      }

      #v(1em)

      // Authors with superscript affiliations
      #set text(fill: white)
      #{
        let author-list = authors
          .enumerate()
          .map(((i, author)) => {
            let affil-num = if author.at("affiliation", default: none) != none {
              // Find affiliation index
              let idx = affiliations.position(a => a == author.affiliation)
              if idx != none { super(str(idx + 1)) } else { none }
            } else if affiliations.len() > 0 and i < affiliations.len() {
              super(str(i + 1))
            } else { none }

            let name-text = author.name
            [#name-text#affil-num]
          })
        author-list.join(h(1.5em))
      }

      // Emails in a clean, discreet line
      #{
        let emails = authors
          .filter(a => a.at("email", default: a.at("contact", default: none)) != none)
          .map(a => a.at("email", default: a.at("contact", default: none)))
        if emails.len() > 0 {
          v(0.3em)
          set text(0.8em, fill: white.darken(90%))
          emails.join([ #sym.dot.c ])
        }
      }

      #v(0.8em)

      // Affiliations list
      // #if affiliations.len() > 0 {
      //   set text(0.7em, fill: white.darken(10%))
      //   for (i, affil) in affiliations.enumerate() {
      //     [#super(str(i + 1))#affil \ ]
      //   }
      // }
    ]
  }

  // Content
  content
}

#let frame(content, counter: none, title: none, fill-body: none, fill-header: none, radius: 0.2em) = {
  let header = none

  if fill-header == none and fill-body == none {
    fill-header = default-color.lighten(75%)
    fill-body = default-color.lighten(85%)
  } else if fill-header == none {
    fill-header = fill-body.darken(10%)
  } else if fill-body == none {
    fill-body = fill-header.lighten(50%)
  }

  if radius == none {
    radius = 0pt
  }

  if counter == none and title != none {
    header = [*#title.*]
  } else if counter != none and title == none {
    header = [*#counter.*]
  } else {
    header = [*#counter:* #title.]
  }

  show stack: set block(breakable: false, above: 0.8em, below: 0.5em)

  stack(
    block(
      width: 100%,
      inset: (x: 0.4em, top: 0.35em, bottom: 0.45em),
      fill: fill-header,
      radius: (top: radius, bottom: 0cm),
      header,
    ),
    block(
      width: 100%,
      inset: (x: 0.4em, top: 0.35em, bottom: 0.45em),
      fill: fill-body,
      radius: (top: 0cm, bottom: radius),
      content,
    ),
  )
}

#let d = counter("definition")
#let definition(content, title: none, ..options) = {
  d.step()
  frame(
    counter: context d.display(x => "Definition " + str(x)),
    title: title,
    content,
    ..options,
  )
}

#let t = counter("theorem")
#let theorem(content, title: none, ..options) = {
  t.step()
  frame(
    counter: context t.display(x => "Theorem " + str(x)),
    title: title,
    content,
    ..options,
  )
}

#let l = counter("lemma")
#let lemma(content, title: none, ..options) = {
  l.step()
  frame(
    counter: context l.display(x => "Lemma " + str(x)),
    title: title,
    content,
    ..options,
  )
}

#let c = counter("corollary")
#let corollary(content, title: none, ..options) = {
  c.step()
  frame(
    counter: context c.display(x => "Corollary " + str(x)),
    title: title,
    content,
    ..options,
  )
}

#let a = counter("algorithm")
#let algorithm(content, title: none, ..options) = {
  a.step()
  frame(
    counter: context a.display(x => "Algorithm " + str(x)),
    title: title,
    content,
    ..options,
  )
}
