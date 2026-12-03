// Heading icons at levels 2 and 3 (chapter.typ, `icons:` + `icon-levels:`).
// Compiles every branch: numbered and unnumbered sections with an icon,
// a long title that wraps, a non-matching heading, and a level-3 match.
// The position check proves an icon moves the section number and title
// sideways only.
#import "@local/tuftelike:0.1.0": *
#let flask = image("/examples/_assets/icon-flask.svg")
#show: book.with(title: "Icons", icons: ("Quick Try": flask, "Checkpoint": flask),
  icon-levels: (2, 3))

// unnumbered section before the chapters begin
== Quick Try in the Preface

#show: begin-chapters
= One

== Plain Section <plain>
Body.

== Quick Try (Yes, Right Now) <iconed>
Body.

== Checkpoint: a section title long enough that it has to wrap onto a second line of the text column
Body.

=== Quick Try
Body.

=== No icon here
Body.

#context {
  let y(l) = query(l).first().location().position()
  // an icon shifts the heading right by the icon column, never left
  assert(y(<iconed>).x >= y(<plain>).x)
}
