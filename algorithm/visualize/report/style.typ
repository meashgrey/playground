// Shared visual style for the FNV-1a statistical report.
// Import in a document with:
//   #import "style.typ": *
//   #show: report-style

#let blue = rgb("#58C4DD")
#let gold = rgb("#F0AC5F")
#let green = rgb("#83C167")
#let yellow = rgb("#FFFF00")
#let red = rgb("#FC6255")
#let purple = rgb("#9A72AC")
#let muted = rgb("#9A9A9A")
#let faint = rgb("#666666")
#let panel = rgb("#0c0c0c")
#let pale-orange = rgb("#FFD6A5")

#let report-style(body) = {
  set page(
    paper: "a4",
    fill: rgb("#000000"),
    margin: (x: 2.05cm, top: 1.75cm, bottom: 2.0cm),
    footer: context align(
      center,
      text(fill: rgb("#6b6b6b"), size: 8pt)[
        FNV-1a statistical report · #counter(page).display("1 / 1")
      ],
    ),
  )

  set text(
    font: "New Computer Modern",
    size: 10.3pt,
    fill: rgb("#ECECEC"),
    lang: "en",
  )
  show math.equation: set text(font: "New Computer Modern Math")
  set par(justify: true, leading: 0.75em, spacing: 1.5em)

  set heading(numbering: "1.1")
  show heading.where(level: 1): set text(
    size: 17pt,
    fill: blue,
    weight: "bold",
  )
  show heading.where(level: 2): set text(
    size: 13pt,
    fill: rgb("#ECECEC"),
    weight: "bold",
  )
  show heading.where(level: 3): set text(
    size: 11.4pt,
    fill: gold,
    weight: "bold",
  )
  show heading.where(level: 1): it => block(
    above: 1.8em,
    below: 1.25em,
    it,
  )
  show heading.where(level: 2): it => block(
    above: 1.4em,
    below: 0.95em,
    it,
  )
  show heading.where(level: 3): it => block(
    above: 1.2em,
    below: 0.85em,
    it,
  )

  show raw: set text(font: "DejaVu Sans Mono", size: 8.5pt, fill: rgb("#ECECEC"))
  show raw.where(block: true): set block(
    fill: rgb("#0c0c0c"),
    stroke: 0.5pt + rgb("#2a2a2a"),
    inset: 9pt,
    radius: 2pt,
    above: 0.9em,
    below: 0.9em,
  )

  show table: set text(size: 8.8pt)
  show figure.caption: set text(size: 8.6pt, fill: muted)
  set figure(gap: 7pt)
  set table(inset: 4.2pt, stroke: 0.4pt + rgb("#2a2a2a"))

  body
}

// Inline highlight for every newly introduced technical concept.
#let concept(body) = highlight(
  fill: pale-orange,
  extent: 1.5pt,
  radius: 2pt,
  text(fill: rgb("#1B1207"), body),
)

#let defn(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + blue),
  above: 0.9em,
  below: 0.9em,
)[*Definition* (#text(fill: blue)[#title]). #body]

#let prop(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + gold),
  above: 0.9em,
  below: 0.9em,
)[*Proposition* (#text(fill: gold)[#title]). #body]

#let note(title, body) = block(
  width: 100%,
  fill: panel,
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.5pt + green),
  above: 0.9em,
  below: 0.9em,
)[*#title.* #body]

#let callout(body) = block(
  width: 100%,
  fill: rgb("#080808"),
  inset: (x: 10pt, y: 7pt),
  radius: 2pt,
  stroke: 0.5pt + rgb("#2a2a2a"),
  above: 0.7em,
  below: 0.7em,
  body,
)

#let fig(path, caption, width: 100%) = figure(
  image(path, width: width),
  caption: caption,
  placement: auto,
)
