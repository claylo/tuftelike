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

#let chapter-heading-rules(theme, labels, note-ext, icons: (:), icon-levels: (3,), doc) = {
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
  show heading.where(level: 2): it => {
    let icon = icon-for(2, it.body)
    if icon == none {
      block(width: 100% + note-ext)[
        #if it.numbering != none {
          styled(theme, "section-number", counter(heading).display(it.numbering))
          linebreak()
        }
        #cased(role(theme, "heading.h2"), it.body)
      ]
    } else {
      // Two rows so the icon lines up with the FIRST line of the title,
      // however long the title runs: section number over the title in the
      // right column, icon beside the title in the left. row-gutter is the
      // paragraph leading, which is the gap the plain layout above gets
      // from its linebreak, so number and title keep the vertical positions
      // they have without an icon (measured: identical).
      let ic = role(theme, "heading.h2-icon")
      let number = if it.numbering != none {
        ([], styled(theme, "section-number", counter(heading).display(it.numbering)))
      } else { () }
      block(width: 100% + note-ext, context grid(
        columns: (ic.width, auto), column-gutter: ic.gutter, row-gutter: par.leading,
        ..number,
        icon-cell(ic, icon), cased(role(theme, "heading.h2"), it.body)))
    }
  }
  // block wrapper: a show rule that returns bare inline content drops the
  // heading's own block, and the heading runs into the next paragraph
  // (fixed 2026-08-17 — it had been doing that in every book-class h3)
  show heading.where(level: 3): it => block(width: 100% + note-ext, {
    let icon = icon-for(3, it.body)
    if icon != none {
      let ic = role(theme, "heading.h3-icon")
      grid(columns: (ic.width, auto), gutter: ic.gutter,
        icon-cell(ic, icon), cased(role(theme, "heading.h3"), it.body))
    } else { cased(role(theme, "heading.h3"), it.body) }
  })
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
