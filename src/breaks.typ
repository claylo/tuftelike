// Chapter/section page breaks that read the build target's media
// ambiently. Shared by mainmatter.typ (typst-side chapters) and
// markdown.typ (raw-typst breaks injected between chapter files).
#import "geometry.typ": current-media

// A recto-forcing break. When the content before it ends on a recto, Typst
// inserts a blank verso to get to the next odd page. The two markers
// bracket the break so folio() can tell that filler page from a real one
// (see is-filler-page below, and runners.typ).
//
// Both markers are unconditional and zero-size, so they never move the
// layout they describe. That is the difference from the conditional
// tag-the-filler schemes, which are BISTABLE under Typst's layout
// iteration (a conditional break shifts the page it queries; the engine
// converges on the no-break state without warning) — probed extensively,
// don't retry those.
#let recto-break() = {
  [#metadata(none) <break-start>]
  pagebreak(to: "odd", weak: true)
  [#metadata(none) <break-end>]
}

// True when physical page `pg` is a blank filler left by a recto-break.
// Call inside context.
//
// The filler, if there is one, is the first empty page at the break, and
// only when that page is a verso. Which page is "first empty" depends on
// where <break-start> landed:
// - after content, it sits on the last content page: the next page is
//   the first empty one;
// - straight after a page() call or a `set page` rule, it sits at the top
//   of a fresh page that is itself the first empty one.
// <break-end> always follows a page break, so its y is a top-of-page
// reference: a start marker no lower than that is at the top of its page.
// Don't test "strictly between the markers" instead — <break-end> lands ON
// the filler when a page() call follows it (a part divider), not after it.
#let is-filler-page(pg) = {
  let starts = query(<break-start>)
  let ends = query(<break-end>)
  starts.zip(ends).any(((s, e)) => {
    let sp = s.location().position()
    let ep = e.location().position()
    let first-empty = if sp.y <= ep.y { sp.page } else { sp.page + 1 }
    calc.even(first-empty) and first-empty == pg
  })
}

// Recto starts in print via recto-break(). Reading media from state is NOT
// bistable: the value is fixed at class start, independent of layout.
#let chapter-break(split, media: auto) = {
  assert(split in ("odd", "soft"), message: "chapter-break: split must be \"odd\" or \"soft\", got " + repr(split))
  let go(m) = if m == "print" and split == "odd" { recto-break() } else { pagebreak(weak: true) }
  if media == auto { context go(current-media()) } else { go(media) }
}
