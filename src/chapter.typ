// Chapter/Appendix opener + H2/H3 treatments + part divider page.
// icons: dict mapping keyword -> image content, e.g. ("Quick Try": image(...)).
// A heading whose text contains a key gets that icon in a column to its
// left; the first matching key wins. icon-levels says which heading levels
// take part: (3,) by default, (2, 3) to include sections, (2,) for
// sections only.
//
// Typst imports are file-scoped, not block-scoped — keep them here, never
// inside a show-rule closure.
#import "utils.typ": plain-text
#import "themes.typ": role, role-args, styled, cased, with-theme
#import "labels.typ": current-labels

#let chapter-heading-rules(theme, labels, note-ext, icons: (:), icon-levels: (3,), number-levels: (2,), doc) = {
  assert(number-levels.all(l => l in (2, 3)),
    message: "number-levels: only heading levels 2 and 3 print a section number, got " + repr(number-levels))
  assert(icon-levels.all(l => l in (2, 3)),
    message: "icon-levels: only heading levels 2 and 3 take icons, got " + repr(icon-levels))
  let icon-for(level, body) = {
    if level not in icon-levels { return none }
    let t = plain-text(body)
    // skip empty keys: "".contains matches every heading
    let hit = icons.pairs().find(((k, _)) => k != "" and t.contains(k))
    if hit != none { hit.last() }
  }
  // The icon column's cell. The icon is ic.height tall and centred on the
  // first line of the title. It takes no vertical room of its own: it is
  // placed inside a box exactly one line of capitals high, so an icon
  // taller than the text overflows evenly above and below instead of
  // pushing the next paragraph down. A heading with an icon is exactly as
  // tall as the same heading without one. Call inside the heading, where
  // the heading's own text size is in effect (em units and the measured
  // line both follow it).
  let icon-cell(ic, icon) = context box(width: ic.width, height: measure([X]).height,
    place(left + horizon, box(height: ic.height, icon)))
  show heading.where(level: 1): it => block(width: 100% + note-ext)[
    #if it.numbering != none {
      let num = counter(heading).display(it.numbering)
      let word = if num.match(regex("^[A-Z]")) != none { labels.appendix } else { labels.chapter }
      // the label word takes the role's case (smallcaps); the number keeps
      // the same font/size but is never cased
      styled(theme, "chapter-label", word)
      text(..role-args(theme, "chapter-label"), [ ] + num.trim("."))
      linebreak()
    }
    #styled(theme, "heading.h1", it.body)
    #v(role(theme, "opener").drop)
  ]
  // A section (level 2) or subsection (level 3) heading: optional section
  // number, a fixed gap, then the title; an optional icon in a column to
  // the left. number-levels says which of the two levels print their
  // number: (2,) by default, (2, 3) to number subsections too.
  //
  // The number and the title are separate blocks with no spacing of their
  // own, so the gap between them is exactly section-number.gap — the plain
  // layout and the icon grid (whose row gutter is the same gap) put number
  // and title in the same vertical positions. Space above and below the
  // whole heading is heading.hN.above / .below, applied to this outer block
  // by base-style. sticky keeps the heading with the text that follows it.
  let tight(body) = block(above: 0pt, below: 0pt, body)   // lint-ok: zero spacing is structure; the gap key carries the rhythm
  // The block is the text column wide, as in the prototype: a long title
  // wraps. Only chapter openers reach into the note column — they always
  // sit on a recto, where that column is to the right. On a verso it is to
  // the LEFT, so widening a block by note-ext there pushes it toward the
  // spine and off the page.
  let section-heading(level, it, title-role, icon-role) = block(width: 100%, sticky: true, {
    let number = if it.numbering != none and level in number-levels {
      styled(theme, "section-number", counter(heading).display(it.numbering))
    }
    let title = cased(role(theme, title-role), it.body)
    let gap = role(theme, "section-number").gap
    let icon = icon-for(level, it.body)
    if icon == none {
      if number != none { tight(number); v(gap) }
      tight(title)
    } else {
      // Two rows so the icon lines up with the FIRST line of the title,
      // however long the title runs: number over title in the right
      // column, icon beside the title in the left.
      let ic = role(theme, icon-role)
      grid(columns: (ic.width, auto), column-gutter: ic.gutter, row-gutter: gap,
        ..if number != none { ([], number) },
        icon-cell(ic, icon), title)
    }
  })
  show heading.where(level: 2): it => section-heading(2, it, "heading.h2", "heading.h2-icon")
  show heading.where(level: 3): it => section-heading(3, it, "heading.h3", "heading.h3-icon")
  doc
}

// theme/labels: auto reads the class's stored values (current-theme /
// current-labels) — pass explicitly only to override.
#let part-divider(number, title, theme: auto, labels: auto) = page(header: none, footer: none)[
  #metadata(none) <divider-page>
  #with-theme(theme, th => {
    let lb = if labels == auto { current-labels() } else { labels }
    let pd = role(th, "part-divider")
    align(center)[
      #v(pd.top)
      #styled(th, "part-label", [#lb.part #number])
      #v(pd.gap)
      #styled(th, "part-title", title)
    ]
  })
]
