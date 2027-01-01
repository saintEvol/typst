// Test the `place` function.

--- place-basic paged ---
#set page("a8")
#place(bottom + center)[E]

= A
#place(right, rect(width: 1.8cm))
#lines(5)

#stack(
  rect(fill: eastern, height: 10pt, width: 100%),
  place(right, dy: 1.5pt)[ABC],
  rect(fill: conifer, height: 10pt, width: 80%),
  rect(fill: forest, height: 10pt, width: 100%),
  10pt,
  block[
    #place(center, dx: -7pt, dy: -5pt)[A]
    #place(center, dx: 7pt, dy: 5pt)[B]
    C #h(1fr) D
  ]
)

--- place-block-spacing paged ---
// Test how the placed element interacts with paragraph spacing around it.
#set page("a8", height: 60pt)

First

#place(bottom + right)[Placed]

Second

--- place-bottom-in-box paged ---
#box(
  fill: aqua,
  width: 30pt,
  height: 30pt,
  place(bottom,
    place(line(start: (0pt, 0pt), end: (20pt, 0pt), stroke: red + 3pt))
  )
)

--- place-horizon-in-boxes paged ---
#box(
  fill: aqua,
  width: 30pt,
  height: 30pt,
  {
    box(fill: yellow, {
      [Hello]
      place(horizon, line(start: (0pt, 0pt), end: (20pt, 0pt), stroke: red + 2pt))
    })
    place(horizon, line(start: (0pt, 0pt), end: (20pt, 0pt), stroke: green + 3pt))
  }
)

--- place-bottom-right-in-box paged ---
#box(fill: aqua)[
  #place(bottom + right)[Hi]
  Hello World \
  How are \
  you?
]

--- place-top-left-in-box paged ---
#box(fill: aqua)[
  #place(top + left, dx: 50%, dy: 50%)[Hi]
  #v(30pt)
  #line(length: 50pt)
]

--- place-float-flow-around paged ---
#set page(height: 80pt)
#set place(float: true)
#place(bottom + center, rect(height: 20pt))
#lines(4)

--- place-float-queued paged ---
#set page(height: 180pt)
#set figure(placement: auto)

#figure(rect(height: 60pt), caption: [I])
#figure(rect(height: 40pt), caption: [II])
#figure(rect(), caption: [III])
A
#figure(rect(), caption: [IV])

--- place-float-align-auto paged ---
#set page(height: 140pt)
#set place(auto, float: true, clearance: 5pt)

#place(rect[A])
#place(rect[B])
1 \ 2
#place(rect[C])
#place(rect[D])

--- place-float-delta paged ---
#place(top + center, float: true, dx: 10pt, rect[I])
A
#place(bottom + center, float: true, dx: -10pt, rect[II])

--- place-float-flow-size paged ---
#set page(width: auto, height: auto)
#set place(float: true, clearance: 5pt)

#place(bottom, rect(width: 80pt, height: 10pt))
#place(top + center, rect(height: 20pt))
#align(center)[A]
#pagebreak()
#align(center)[B]
#place(bottom, scope: "parent", rect(height: 10pt))

--- place-float-flow-size-alone paged ---
#set page(width: auto, height: auto)
#set place(float: true, clearance: 5pt)
#place(auto)[A]

--- place-float-fr paged ---
#set page(height: 120pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#place(top + center, rect[I])
#place(bottom + center, scope: "parent", rect[II])

A
#v(1fr)
B
#colbreak()
C
#align(bottom)[D]

--- place-float-rel-sizing paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#place(top + center, scope: "parent", rect[I])
#place(top + center, rect[II])

// This test result is not ideal: The first column takes 30% of the full page,
// while the second takes 30% of the remaining space since there is no concept
// of `full` for followup pages.
#set align(bottom)
#rect(width: 100%, height: 30%)
#rect(width: 100%, height: 30%)

--- place-float-block-backlog paged ---
#set page(height: 100pt)
#v(60pt)
#place(top, float: true, rect())
#list(.."ABCDEFGHIJ".clusters())

--- place-float-clearance-empty paged ---
// Check that we don't require space for clearance if there is no content.
#set page(height: 100pt)
#v(1fr)
#table(
  columns: (1fr, 1fr),
  lines(2),
  [],
  lines(8),
  place(auto, float: true, block(width: 100%, height: 100%, fill: aqua))
)

--- place-float-column-align-auto paged ---
#set page(height: 150pt, columns: 2)
#set place(auto, float: true, clearance: 10pt)
#set rect(width: 75%)

#place(rect[I])
#place(rect[II])
#place(rect[III])
#place(rect[IV])

#lines(6)

#place(rect[V])
#place(rect[VI])

--- place-float-column-queued paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 75%)
#set text(costs: (widow: 0%, orphan: 0%))

#lines(3)

#place(top, rect[I])
#place(top, rect[II])
#place(bottom, rect[III])

#lines(3)

--- place-float-twocolumn paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#place(top + center, scope: "parent", rect[I])
#place(top + center, rect[II])
#lines(4)
#place(top + center, rect[III])
#block(width: 100%, height: 70pt, fill: conifer)
#place(bottom + center, scope: "parent", rect[IV])
#place(bottom + center, rect[V])
#v(1pt, weak: true)
#block(width: 100%, height: 60pt, fill: aqua)

--- place-float-twocolumn-queued paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, scope: "parent", clearance: 10pt)
#let t(align, fill) = place(top + align, rect(fill: fill, height: 25pt))

#t(left, aqua)
#t(center, forest)
#t(right, conifer)
#lines(7)

--- place-float-twocolumn-align-auto paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#place(auto, scope: "parent", rect[I]) // Should end up `top`
#lines(4)
#place(auto, scope: "parent", rect[II])  // Should end up `bottom`
#lines(4)

--- place-float-twocolumn-fits paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#lines(6)
#place(auto, scope: "parent", rect[I])
#lines(12, "1")

--- place-float-twocolumn-fits-not paged ---
#set page(height: 100pt, columns: 2)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#lines(10)
#place(auto, scope: "parent", rect[I])
#lines(10, "1")

--- place-float-twocolumn-footnotes paged ---
// Test that footnotes in parent-scoped floats aren't lost.
#set page(height: 140pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#set place(scope: "parent", float: true, clearance: 6pt)

#place(top + center)[*Title* #footnote[A]]
#lines(3)
B #footnote[B]
#place(auto, rect(width: 100%, fill: aqua)[C #footnote[C]])
#lines(3, "A")

--- place-float-threecolumn paged ---
#set page(height: 100pt, columns: 3)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

#place(bottom + center, scope: "parent", rect[I])
#lines(21)
#place(top + center, scope: "parent", rect[II])

--- place-float-threecolumn-block-backlog paged ---
#set page(height: 100pt, columns: 3)
#set place(float: true, clearance: 10pt)
#set rect(width: 70%)

// The most important part of this test is that we get the backlog of the
// conifer (green) block right.
#place(top + center, scope: "parent", rect[I])
#block(fill: aqua, width: 100%, height: 70pt)
#block(fill: conifer, width: 100%, height: 160pt)
#place(bottom + center, scope: "parent", rect[II])
#place(top, rect(height: 40%)[III])
#block(fill: yellow, width: 100%, height: 60pt)

--- place-float-counter paged ---
#let c = counter("c")
#let cd = context c.display()

#set page(
  height: 100pt,
  margin: (y: 20pt),
  header: [H: #cd],
  footer: [F: #cd],
  columns: 2,
)

#let t(align, scope: "column", n) = place(
  align,
  float: true,
  scope: scope,
  clearance: 10pt,
  line(length: 100%) + c.update(n),
)

#t(bottom, 6)
#cd
#t(top, 3)
#colbreak()
#cd
#t(scope: "parent", bottom, 11)
#colbreak()
#cd
#t(top, 12)

--- place-float-span paged ---
// Test elements that span the columns at their position in the flow.
#set page(height: 160pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#let span(body, ..args) = place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: 20pt, fill: aqua, body),
  ..args,
)

#lines(7)
#span[1]
#lines(8)

--- place-float-span-multiple paged ---
// Test multiple spanning elements in one page. The last one doesn't fit into
// the first page and thus moves to the top of the second one, while the columns
// continue to fill the first page.
#set page(height: 160pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#let span(body, height: 20pt) = place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: height, fill: aqua, body),
)

#lines(4)
#span[1]
#lines(4, "A")
#span[2]
#lines(2, "1")
#span(height: 40pt)[3]
#lines(12, "A")

--- place-float-span-queued paged ---
// Test that multiple elements that don't fit into a page stay in order.
#set page(height: 90pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#let float(where, height, body) = place(
  where,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: height, fill: aqua, body),
)

#lines(4)
#float(horizon, 50pt)[1]
#float(horizon, 10pt)[2]
#float(auto, 10pt)[3]
#lines(10, "A")

--- place-float-span-short-above paged ---
// Test that a spanning element doesn't leave a single line above it.
#set page(height: 90pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(2)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua),
)
#lines(4, "A")

--- place-float-span-short-below paged ---
// Test that a spanning element moves to the bottom if there isn't enough space
// for further columns below it.
#set page(height: 100pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(6)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: 20pt, fill: aqua),
)
#lines(6, "A")

--- place-float-span-at-end paged ---
// Test that the columns before a spanning element at the very end are balanced.
#set page(height: 100pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(6)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: 20pt, fill: aqua),
)

--- place-float-span-sticky paged ---
// Test that headings stay with the text instead of being stranded above a
// spanning element.
#set page(height: 140pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(5)
= Heading
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua),
)
#lines(5, "A")

--- place-float-span-footnotes paged ---
// Test that footnotes above and in spanning elements end up at the bottom of
// the page.
#set page(height: 180pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(3)
A #footnote[A]
#lines(3)
B #footnote[B]
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua)[C #footnote[C]],
)
#lines(2, "A")
D #footnote[D]

--- place-float-span-footnotes-fit-not paged ---
// Test that a spanning element doesn't separate footnotes from their markers.
#set page(height: 120pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#lines(3)
A #footnote[#lines(3)]
#lines(3)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: 25pt, fill: aqua),
)
#lines(8, "A")

--- place-float-span-column-bottom paged ---
// Test that an element at the bottom of a column stays at the bottom of the
// page.
#set page(height: 160pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#place(bottom, float: true, clearance: 4pt, rect(width: 100%, fill: forest)[Note #footnote[N]])
#lines(6)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua),
)
#lines(8, "A")

--- place-float-span-column-bottom-end paged ---
// Test that a spanning element doesn't move below an element at the bottom of
// a column when there is no space left for text.
#set page(height: 130pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#place(bottom, float: true, clearance: 4pt, rect(width: 100%, height: 20pt, fill: forest))
#lines(8)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, height: 25pt, fill: aqua),
)
#lines(8, "A")

--- place-float-span-column-bottom-queued paged ---
// Test that a spanning element doesn't overtake another one when there are
// queued floats between them.
#set page(height: 130pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#let span(body) = place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua, body),
)

#lines(4)
#span[1]
#place(bottom, float: true, clearance: 4pt, rect(width: 100%, height: 25pt, fill: forest))
#place(bottom, float: true, clearance: 4pt, rect(width: 100%, height: 25pt, fill: forest))
#span[2]
#lines(4, "A")

--- place-float-column-second-fit-not paged ---
// Test that a float that is too high for the second column goes to the next
// page instead of overlapping the element at the top.
#set page(height: 100pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)

#place(top, scope: "parent", float: true, rect(width: 100%, height: 45pt))
#place(bottom, float: true, rect(width: 100%, height: 40pt, fill: aqua))
A

--- place-float-column-balanced-high paged ---
// Test that a float that is higher than the balanced columns doesn't overlap
// the text or leave the page.
#set page(height: 120pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt, balanced: true)

#place(bottom, float: true, clearance: 4pt, rect(width: 100%, height: 50pt, fill: aqua))
#lines(3)

--- place-float-span-title paged ---
// Test spanning elements in combination with other parent-scoped floats.
#set page(height: 160pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#set place(scope: "parent", float: true, clearance: 6pt)

#place(top + center)[*Title*]
#lines(6)
#place(horizon, rect(width: 100%, fill: aqua))
#lines(4, "A")
#place(bottom + center, rect(width: 50%, fill: forest))
#lines(3, "1")

--- place-float-span-align paged ---
// Test horizontal alignment and offsets.
#set page(height: 140pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#set place(scope: "parent", float: true, clearance: 6pt)

#lines(4)
#place(horizon + center, rect(width: 50%, fill: aqua))
#lines(4, "A")
#place(horizon + right, dx: -10pt, rect(width: 50%, fill: aqua))
#lines(4, "1")

--- place-float-span-single-column paged ---
// Test that this also works without any columns.
#set page(height: 90pt)
#set place(scope: "parent", float: true, clearance: 6pt)

#lines(2)
#place(horizon, rect(fill: aqua))
#lines(2, "A")
#place(horizon, rect(height: 40pt, fill: aqua))
#lines(2, "1")

--- place-float-span-container paged ---
// Test spanning elements in a container.
#set page(width: 180pt, height: auto)
#set place(scope: "parent", float: true, clearance: 6pt)

#rect(columns(2, gutter: 10pt)[
  #lines(5)
  #place(horizon, rect(width: 100%, fill: aqua))
  #lines(4, "A")
])

#rect(height: 60pt, columns(2, gutter: 10pt)[
  #lines(4)
  #place(horizon, rect(width: 100%, height: 30pt, fill: aqua))
  #lines(2, "A")
])

--- place-float-span-balanced paged ---
// Test a spanning element if the page's columns are balanced, too.
#set page(height: 160pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt, balanced: true)

#lines(5)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua),
)
#lines(6, "A")

--- place-float-span-line-numbers paged ---
// Test that line numbers are only reset once per page.
#set page(height: 140pt, width: 180pt, columns: 2, margin: (x: 25pt))
#set columns(gutter: 10pt)
#set par.line(numbering: "1", numbering-scope: "page")

#lines(5)
#place(
  horizon,
  scope: "parent",
  float: true,
  clearance: 6pt,
  rect(width: 100%, fill: aqua),
)
#lines(3, "A")

--- place-float-span-introspection paged ---
// Test that elements are counted in the right order.
#set page(height: 140pt, width: 180pt, columns: 2)
#set columns(gutter: 10pt)
#set place(scope: "parent", float: true, clearance: 6pt)
#let c = counter("c")
#let next = c.step() + context c.display()

#place(horizon, rect(width: 100%, fill: aqua, next))
#next \ #next \ #next \ #next
#place(horizon, rect(width: 100%, fill: aqua, next))
#next \ #next \ #next \ #next

--- place-float-span-column-scope paged ---
// Error: 2-53 vertical floating placement must be `auto`, `top`, or `bottom`
#place(horizon, scope: "column", float: true)[Hello]

--- place-float-missing paged ---
// Error: 2-20 automatic positioning is only available for floating placement
// Hint: 2-20 you can enable floating placement with `place(float: true, ..)`
#place(auto)[Hello]

--- place-float-center-horizon paged ---
// Error: 2-45 vertical floating placement must be `auto`, `top`, or `bottom`
#place(center + horizon, float: true)[Hello]

--- place-float-horizon paged ---
// Error: 2-36 vertical floating placement must be `auto`, `top`, or `bottom`
#place(horizon, float: true)[Hello]

--- place-float-default paged ---
// Error: 2-27 vertical floating placement must be `auto`, `top`, or `bottom`
#place(float: true)[Hello]

--- place-flush paged ---
#set page(height: 120pt)
#let floater(align, height) = place(
  align,
  float: true,
  rect(width: 100%, height: height),
)

#floater(top, 30pt)
A

#floater(bottom, 50pt)
#place.flush()
B // Should be on the second page.

--- place-flush-figure paged ---
#set page(height: 120pt)
#let floater(align, height, caption) = figure(
  placement: align,
  caption: caption,
  rect(width: 100%, height: height),
)

#floater(top, 30pt)[I]
A

#floater(bottom, 50pt)[II]
#place.flush()
B // Should be on the second page.

--- issue-place-base paged ---
// Test that placement is relative to container and not itself.
#set page(height: 80pt, margin: 0pt)
#place(right, dx: -70%, dy: 20%, [First])
#place(left, dx: 20%, dy: 60%, [Second])
#place(center + horizon, dx: 25%, dy: 25%, [Third])

--- issue-1368-place-pagebreak paged ---
// Test placing on an already full page.
// It shouldn't result in a page break.
#set page(height: 40pt)
#block(height: 100%)
#place(bottom + right)[Hello world]

--- issue-2199-place-spacing-bottom paged ---
// Test that placed elements don't add extra block spacing.
#show figure: set block(spacing: 4em)

Paragraph before float.
#figure(rect(), placement: bottom)
Paragraph after float.

--- issue-2199-place-spacing-default paged ---
#show place: set block(spacing: 4em)

Paragraph before place.
#place(rect())
Paragraph after place.

--- issue-2595-float-overlap paged ---
#set page(height: 80pt)

1
#place(auto, float: true, block(height: 100%, width: 100%, fill: aqua))
#place(auto, float: true, block(height: 100%, width: 100%, fill: red))
#lines(7)

--- place-float-beside paged ---
// Text flows around an element at the side, over several paragraphs.
#set page(width: 140pt, height: auto)
#set par(justify: true, spacing: 0.65em)
#set text(8pt)
#let side(where) = place(where, float: true, clearance: 6pt, rect(width: 44pt, height: 48pt, fill: aqua))
#side(right)
#lorem(11)

#lorem(22)

#side(left)
#lorem(30)

--- place-float-beside-first-line-indent paged ---
// Each paragraph keeps its first-line indent.
#set page(width: 140pt, height: auto)
#set par(first-line-indent: (amount: 1em, all: true), spacing: 0.65em)
#set text(8pt)
#place(left, float: true, clearance: 6pt, rect(width: 40pt, height: 40pt, fill: aqua))
#lorem(7)

#lorem(18)

--- place-float-beside-clear paged ---
// Anything but a paragraph goes below the element.
#set page(width: 140pt, height: auto)
#set text(8pt)
#place(right, float: true, clearance: 6pt, rect(width: 44pt, height: 48pt, fill: aqua))
#lorem(6)

= Heading
#lorem(8)

#place(left, float: true, rect(width: 44pt, height: 30pt, fill: lime))
#block(width: 100%, fill: silver)[Block]

--- place-float-beside-column-break paged ---
// The element and the lines next to it never end up in different columns.
#set page(width: 220pt, height: 90pt, columns: 2, margin: 8pt)
#set columns(gutter: 8pt)
#set text(8pt)
#lorem(16)

#place(right, float: true, clearance: 4pt, rect(width: 40pt, height: 46pt, fill: aqua))
#lorem(22)

--- place-float-beside-too-wide paged ---
// If there is too little room next to it, no text flows around the element.
#set page(width: 100pt, height: auto, margin: 10pt)
#set text(8pt)
#place(right, float: true, clearance: 6pt, rect(width: 60pt, height: 20pt, fill: aqua))
#lorem(6)

--- place-float-beside-ragged paged ---
// Works with simple line breaks, equations, and links.
#set page(width: 140pt, height: auto)
#set par(justify: false)
#set text(8pt)
#place(left, float: true, clearance: 6pt, rect(width: 40pt, height: 40pt, fill: aqua))
Some #link("https://typst.app/")[linked text that is long enough to span two
lines], an equation $a^2 + b^2 = c^2$ and a few more words until the lines are
below the element and have their full width again.

--- place-float-beside-introspection paged ---
// The placed content can be found where it is.
#set page(width: 140pt, height: 200pt, margin: 10pt)
#set text(8pt)
#place(right, float: true, clearance: 6pt, box(width: 40pt, height: 40pt)[#metadata("x") <it>])
#lorem(20)
#context test(locate(<it>).position().x, 90pt)

--- place-float-beside-center paged ---
// Error: 2-46 vertical floating placement must be `auto`, `top`, or `bottom`
#place(center, float: true, rect(width: 1pt))
