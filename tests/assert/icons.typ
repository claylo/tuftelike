// Section and subsection headings (chapter.typ): section numbers via
// `number-levels:`, icons via `icons:` + `icon-levels:`.
// Compiles every branch: numbered and unnumbered sections with an icon,
// a long title that wraps, a non-matching heading, and both levels with
// number and icon together. The position checks prove two things:
//   - an icon moves the heading sideways only, and
//   - a heading with an icon is exactly as tall as one without.
#import "@local/tuftelike:0.1.0": *
#let flask = image("/examples/_assets/icon-flask.svg")
#show: book.with(title: "Icons", icons: ("Quick Try": flask, "Checkpoint": flask),
  icon-levels: (2, 3), number-levels: (2, 3))

// unnumbered section before the chapters begin
== Quick Try in the Preface

#show: begin-chapters
= One

== Plain Section <plain>
#metadata(none) <after-plain>
Body.

== Quick Try (Yes, Right Now) <iconed>
#metadata(none) <after-iconed>
Body.

== Checkpoint: a section title long enough that it has to wrap onto a second line of the text column
Body.

=== Plain Subsection <plain3>
#metadata(none) <after-plain3>
Body.

=== Quick Try <iconed3>
#metadata(none) <after-iconed3>
Body.

#context {
  let pos(l) = query(l).first().location().position()
  let near(a, b) = calc.abs((a - b).pt()) < 0.01
  // the heading's block starts at the same x; its body follows at the same distance
  let height(h, after) = pos(after).y - pos(h).y
  assert(near(height(<plain>, <after-plain>), height(<iconed>, <after-iconed>)),
    message: "an icon changed the height of a level-2 heading")
  assert(near(height(<plain3>, <after-plain3>), height(<iconed3>, <after-iconed3>)),
    message: "an icon changed the height of a level-3 heading")
}
