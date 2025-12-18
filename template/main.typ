#import "@local/amrita-ppt:0.2.0": *

#show: slides.with(
  title: "A Comprehensive Presentation on Advanced Topics",
  subtitle: "Exploring the Depths of Knowledge",
  authors: (
    (name: "Dr. Alice Smith", email: "alice.smith@example.com"),
    (name: "Dr. Bob Johnson", email: "bob.johnson@example.com"),
  ),
  affiliations: (
    "Institute of Advanced Studies",
    "Global Research University",
  ),
  event: "International Conference on Innovations",
  layout: "medium",
  date: "March 15-18, 2023",
  // dense-mode: true,
  // title-theme: "minimal",
  // team-logo: image("team-logo.svg"),
)

#show raw: set block(fill: silver.lighten(65%), width: 100%, inset: 1em)


== Outline

#outline(depth: 2)

= Usage

== Setup

To start, just use the following preamble.

```typst
#import "local/amrita-ppt:0.2.0": *

#show: slides.with(
  title: "Insert your title here", // Required
  subtitle: none,
  date: none,
  // Simple author format:
  authors: "John Doe",
  // Or detailed format with affiliations:
  authors: (
    (name: "Author One", email: "one@example.com"),
    (name: "Author Two"),
  ),
  affiliations: (
    "University A",
    "University B",
  ),
  event: "Conference Name",  // Optional event/conference name
  layout: "medium",
  ratio: 4/3,
  title-color: none
)

Insert your content here.
```

== Content

- *Level-one headings* corresponds to new sections.
- *Level-two headings* corresponds to new slides.
- Blank space can be filled with *vertical spaces* like `#v(1fr)`.

```typst
== Outline

#outline()

= First section

== First slide

#figure(image("figure.png", width: 60%), caption: "Caption")

#v(1fr)

#lorem(20)
```

...and longer slides can be automatically numbered.

=== Subsubtitles

Note that level-three headings do not break pages.

= Components

== Definitions, theorems and others

#definition(title: "An interesting definition")[
  #lorem(10)
]

#theorem(title: "An interesting theorem", fill-header: orange.lighten(65%), radius: 0.2em)[
  Let $p(x, y)$ a probability distribution, we have,
  $
    p(x, y) &= p(x) p(y | x).
  $
]

#lemma(title: "An interesting lemma")[
  #lorem(20)
]

#corollary(title: "An interesting corollary")[
  #lorem(30)
]

= Footnotes and Citations

== Footnotes

Footnotes#footnote[This is a footnote that appears at the bottom of the slide.] are useful for adding additional context without cluttering the main content.

You can add multiple footnotes#footnote[Second footnote here.] in a single slide#footnote[And a third one!].

```typst
Some text#footnote[This is a footnote.]
```

== Citations

You can cite references from your bibliography file. For example, see @Nobody06 for more details.

Citations can also be used inline: #cite(<Nobody06>, form: "prose") discusses this topic in detail.

```typst
// Add bibliography at the top of your document
#bibliography("demo.bib", style: "ieee")

// Then cite using:
@Nobody06           // Numbered citation
#cite(<Nobody06>, form: "prose")  // Prose form
```


= Summary

== Summary

- This theme's for simple and static slides.
- Slides are named according to the headings.
- Some more components are available.

#bibliography("demo.bib", style: "ieee")