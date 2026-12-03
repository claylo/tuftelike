#import "utils.typ": plain-text
#import "themes.typ": styled
#import "breaks.typ": is-filler-page

// Running heads: verso "N   CHAPTER", recto "SECTION   N", set flush with
// the page's OUTER edge (the folio extends into the note column via
// negative padding — the header box itself only spans the text column).
//
// A page gets NO running head when it is:
// - a blank filler left by a recto-forcing break (is-filler-page);
// - a chapter opener, numbered or not (a level-1 heading on the page);
// - tagged <divider-page> or <no-folio>;
// - before <chapters-begin-here>, unless the page has a numbering set.
//
// That last case is how front sections get folios: the class leaves page
// numbering unset, so title/copyright/contents pages stay bare, and a book
// that wants numbered front sections opts in with
//     #set page(numbering: "i", footer: none)
// before them and `#set page(numbering: "1", footer: none)` before
// `#show: begin-chapters`. The folio prints in the page's own numbering.
//
// Every other page carries one — including the last page of a chapter
// when it faces the next opener.
//
// Cost note: the heading queries rescan every heading on every page —
// measured ~O(n²): +0.3s at 300pp, +1.3s at 600pp on a bare doc.
// Acceptable for the supported page-count ranges; revisit with a
// cached-state design only if 1000+ page books become a target.

// The title a running head carries on physical page `pg`: the body of the
// last heading, among the given levels, that starts ON OR BEFORE that page.
// Returns an upper-cased string, or none before the first such heading.
// Call inside context.
//
// - verso heads pass levels: (1,) — the chapter.
// - recto heads pass levels: (1, 2) — the section, so a section that opens
//   part-way down a page names that page, and a chapter that has not
//   reached its first section yet shows the chapter title. This is the
//   prototype's first-print rule.
//
// Two ways to get this wrong, both shipped before: `before(here())` stops
// at the TOP of the page, because that is where the header sits, so a
// section opening mid-page went unnamed until the next recto; and looking
// for a level-2 heading first, falling back to level 1, put the previous
// chapter's last section on the early pages of a chapter.
#let runner-title(pg, levels: (1,), alt-runners: (:)) = {
  let hs = query(heading).filter(h => h.level in levels and h.location().page() <= pg)
  if hs.len() == 0 { return none }
  let t = plain-text(hs.last().body)
  upper(alt-runners.at(t, default: t))
}

#let folio(theme, note-ext: 0mm, media: "screen", alt-runners: (:)) = context {
  let pg = here().page()
  if query(<chapters-begin-here>).len() == 0 { return }
  let begin = query(<chapters-begin-here>).first().location().page()
  let numbering = here().page-numbering()
  if pg < begin and numbering == none { return }
  if is-filler-page(pg) { return }
  let markers = query(selector(<divider-page>).or(selector(<no-folio>)))
  if markers.any(m => m.location().page() == pg) { return }
  let h1-pages = query(heading.where(level: 1)).map(h => h.location().page())
  if h1-pages.contains(pg) { return }
  let numtxt = counter(page).display(if numbering == none { "1" } else { numbering })
  let style(body) = styled(theme, "folio", body)
  // verso: outer edge is LEFT of the text column (note column side in
  // book mode); recto: outer edge is RIGHT. Screen media keeps the note
  // column on the right for every page, so only recto-style extension
  // applies there.
  let verso = media == "print" and calc.even(pg)
  if verso {
    let title = runner-title(pg, levels: (1,), alt-runners: alt-runners)
    pad(left: -note-ext, align(left, style([#numtxt#h(2em)#title])))
  } else {
    let title = runner-title(pg, levels: (1, 2), alt-runners: alt-runners)
    pad(right: -note-ext, align(right, style([#title#h(2em)#numtxt])))
  }
}
