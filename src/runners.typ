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
// Cost note: the before(here()) heading queries rescan all headings so far
// on every page — measured ~O(n²): +0.3s at 300pp, +1.3s at 600pp on a
// bare doc. Acceptable for the supported page-count ranges; revisit with
// a cached-state design only if 1000+ page books become a target.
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
  let shorten(t) = alt-runners.at(t, default: t)
  let numtxt = counter(page).display(if numbering == none { "1" } else { numbering })
  let style(body) = styled(theme, "folio", body)
  let before(lvl) = {
    let hs = query(heading.where(level: lvl).before(here()))
    if hs.len() == 0 { none } else { upper(shorten(plain-text(hs.last().body))) }
  }
  // verso: outer edge is LEFT of the text column (note column side in
  // book mode); recto: outer edge is RIGHT. Screen media keeps the note
  // column on the right for every page, so only recto-style extension
  // applies there.
  let verso = media == "print" and calc.even(pg)
  if verso {
    pad(left: -note-ext, align(left, style([#numtxt#h(2em)#before(1)])))
  } else {
    let title = if before(2) != none { before(2) } else { before(1) }
    pad(right: -note-ext, align(right, style([#title#h(2em)#numtxt])))
  }
}
