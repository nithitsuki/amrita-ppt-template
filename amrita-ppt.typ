#let default-color = rgb("#A4123F")
#let logo-path = "amrita-logo.svg"
#let bar-height = 1.33em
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
  title-theme: none,
) = {
  let (height, space) = layouts.at(layout)
  set page(
    header: place(dx: -2em, dy: 0em, rect(
      fill: white,
      width: 200%,
      height: bar-height,
    )),
    footer: {place(dx: -2em, dy: -0.5em, rect(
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
    ])},
    fill: default-color,
    margin: (left: 1.25em, right: 1.25em, top: 3em, bottom: 1em),
  )
  place(bottom + right, dy: -0.7em, image(logo-path, width: 13em))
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
  dense-mode: false,
  title-theme: none,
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
    header-ascent: 0%,
    margin: (top: 4.5em),
    header: context {
      let margin = 0.5 * space

      // --- 1. Draw the Static Top Bar (Always Visible) ---
      place(
        top + left,
        dx: -1.6 * margin,
        dy: 0em,
        rect(
          fill: default-color,
          width: 100% + 3.2 * margin,
          height: bar-height,
          stroke: none,
          inset: (x: 1em),
        )[
          #set text(fill: white, size: 0.8em)
          #if dense-mode == true {
            align(horizon)[
              #grid(
                columns: (1fr, auto),
                align: (left, right),
                if title != none { title }, if date != none { date },
              )
            ]
          }
        ],
      )

      // --- 2. Dynamic Running Header Logic ---
      let page = here().page()

      // Query ALL headings so we can detect if an L1 overrides an L2
      let all-headings = query(heading)

      // Find the last heading (L1 or L2) that occurred before or on this page
      let last-heading = all-headings.rev().find(x => x.location().page() <= page and x.level <= 2)

      // Only show the running header if the last relevant heading was Level 2
      if last-heading != none and last-heading.level == 2 {
        set align(top)
        set text(1.4em, weight: "bold", fill: title-color)

        // Push text down below the colored bar
        v(bar-height + 0.5em)

        block(
          last-heading.body
            + if not last-heading.location().page() == page [
              #{ numbering("(i)", page - last-heading.location().page() + 1) }
            ],
        )
      }
    },
    footer: context {
      let margin = 0.5 * space
      place(
        bottom + left,
        dx: -1.6 * margin, // Pull left to cover margin
        rect(
          fill: default-color,
          width: 100% + 3.2 * margin, // Compensate width for the left pull
          height: bar-height,
          stroke: none,
          inset: (x: 1em, y: 0em), // Horizontal padding inside the bar
        )[
          #set text(fill: white)
          #align(horizon)[
            #grid(
              columns: (1fr, auto, 1fr),
              // Left space, Content width, Right space
              align: (left, center, right),

              counter(page).display("1/1", both: false),
              //left

              if dense-mode == true and event != none {
                text(event, size: 0.85em) //middle
              },

              image(logo-path, width: 4.25em),
              //right
            )
          ]
        ],
      )
    },
  )
  set outline(title: none, target: heading.where(level: 1))
  set bibliography(title: none)

  // Rules
  show heading.where(level: 1): h1 => {
    pagebreak()
    v(-space / 2)
    align(center + horizon, text(h1.body, size: 1.5em))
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

    title-slide(team-logo: team-logo, event: event, date: date, title-theme: title-theme)[
      // Big white title
      #v(0.5em, weak: false)
      #text(2.0em, weight: "bold", fill: white, title)
      #v(1em, weak: true)

      // Darker subtitle
      #if subtitle != none {
        text(1.21em, fill: white.darken(90%), subtitle)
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
      #if affiliations.len() > 0 {
        set text(0.7em, fill: white.darken(10%))
        for (i, affil) in affiliations.enumerate() {
          [#super(str(i + 1))#affil \ ]
        }
      }
    ]
  }

  // Content
  content
}


// sketch of a framed box for theorems, definitions, etc.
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
