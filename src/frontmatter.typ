#import "typography.typ": tufte-quote
#import "utils.typ": plain-text
#import "themes.typ": role, role-args, styled
#import "labels.typ": default-labels

#let isbn-lines(isbn) = {
  if isbn == none { () }
  else if type(isbn) == str { ("ISBN " + isbn,) }
  else { isbn.pairs().map(((fmt, num)) => "ISBN " + num + " (" + fmt + ")") }
}

// A front-matter page: no note column, no folio. With the class's
// marginalia-config passed as `config:`, the text block runs from the
// body's inner margin (binding gutter included) to the outer safety line,
// so front matter starts on the same left edge as the body text and uses
// the full width the note column would otherwise take. In print the two
// sides mirror; on screen the inner margin is the left one, which keeps
// the measure — and so every line break — the same in both.
//
// This is the prototype's print-proven block, give or take 2mm at the
// outer edge. The earlier symmetric 25.4mm margins were 19pt narrower on
// crown quarto, enough to wrap a title that had fit on one line.
//
// Without a config (bare fixtures) it falls back to those symmetric margins.
#let frontmatter-page(paper, media, body, config: none) = {
  let sides = if config == none { (left: 25.4mm, right: 25.4mm) }
    else if media == "print" { (inside: config.inner.far, outside: config.outer.far) }
    else { (left: config.inner.far, right: config.outer.far) }
  page(margin: sides + (top: 25.4mm, bottom: 19.05mm), header: none, footer: none, body)
}

// Each element is its own block with no spacing of its own, so the three
// gap keys in the title-page role ARE the distances between them. The
// defaults are calibrated against the prototype's first-print title page
// (line positions measured with mutool), not derived from its source: the
// prototype's 8em and 2em picked up paragraph spacing and a baseline shift
// on the way to the page.
#let title-page(theme, title: none, subtitle: none, authors: (), release: none,
                publisher: none) = align(left, {
  let tp = role(theme, "title-page")
  set block(spacing: 0pt)   // lint-ok: zero block spacing is structure; the gap keys carry the rhythm
  block(authors.map(a => styled(theme, "title-page.author", a)).join(linebreak()))
  v(tp.gap-author-title)
  if title != none { block(styled(theme, "title-page.title", title)) }
  if subtitle != none { v(tp.gap-subtitle); block(styled(theme, "title-page.subtitle", subtitle)) }
  if release != none { v(tp.gap-release); block(styled(theme, "title-page.release", release)) }
  if publisher != none {
    align(bottom + left, styled(theme, "title-page.publisher", publisher.at("name", default: publisher)))
  }
})

// One block with no spacing of its own. The pages below put explicit gaps
// between these, so every gap key in their roles is an exact distance.
#let tight(body) = block(above: 0pt, below: 0pt, body)   // lint-ok: zero spacing is structure; the gap keys carry the rhythm

// Copyright page, set at the foot of the page in the prototype's order,
// which follows Tufte's Beautiful Evidence: the author's note, the
// copyright line, ISBNs, the publisher's name / address / website in small
// caps, the disclaimer a size smaller, and the release line in italic at
// the very bottom. Every piece is optional; gaps are calibrated to the
// prototype's first-print page.
#let copyright-page(theme, copyright: (:), publisher: none, labels: default-labels) = align(bottom + left, {
  let cr = role(theme, "copyright")
  set text(..role-args(theme, "copyright.base"))
  let items = ()   // (kind, content), top to bottom
  if "extra" in copyright { items.push(("extra", copyright.extra)) }
  if "holders" in copyright {
    items.push(("line", [Copyright © #copyright.at("year", default: "") #copyright.holders]))
  }
  for line in isbn-lines(copyright.at("isbn", default: none)) { items.push(("line", line)) }
  if publisher != none {
    let p = if type(publisher) == dictionary { publisher } else { (name: publisher) }
    if p.at("name", default: none) != none {
      items.push(("line", styled(theme, "copyright.publisher", [#labels.published-by #p.name])))
    }
    if p.at("address", default: none) != none {
      items.push(("line", styled(theme, "copyright.publisher", p.address)))
    }
    if p.at("website_url", default: none) != none {
      items.push(("line", styled(theme, "copyright.website", p.website_url)))
    }
  }
  if "disclaimer" in copyright {
    items.push(("disclaimer", styled(theme, "copyright.disclaimer", copyright.disclaimer)))
  }
  if "release-line" in copyright {
    items.push(("release", styled(theme, "copyright.release", copyright.release-line)))
  }
  let gap-before(prev, kind) = if kind == "release" { cr.release-gap }
    else if kind == "disclaimer" { cr.disclaimer-gap }
    else if prev == "extra" { cr.extra-gap }
    else { cr.line-gap }
  for (i, (kind, body)) in items.enumerate() {
    if i > 0 { v(gap-before(items.at(i - 1).first(), kind)) }
    tight(body)
  }
  v(cr.foot)
})

// Dedication: flush left, a fixed drop from the top of the page, as in the
// prototype and Beautiful Evidence.
// Polymorphic: string | array | dict(author -> dedication)
#let dedication-page(theme, dedication) = align(top + left, {
  let dd = role(theme, "dedication")
  v(dd.top)
  set text(..role-args(theme, "dedication"))
  if type(dedication) == str { dedication }
  else if type(dedication) == array { dedication.join(v(dd.gap)) }
  else {
    dedication.pairs().map(((who, what)) => [#what #v(dd.attrib-gap) #text(style: "normal", smallcaps(who))]).join(v(dd.group-gap))
  }
})

// Epigraph page. theme.epigraph-style picks the look:
//   "caps"   (default) the prototype's page, after Beautiful Evidence: sans
//            capitals, flush left from the top of the page, each
//            attribution in the same face a short gap below its quote
//   "quote"  indented serif blockquotes with a right-aligned italic
//            attribution, the group centred vertically
// Polymorphic: string | (quote, author) | array | dict(author -> quote)
#let epigraph-page(theme, epigraphs) = {
  let style = theme.at("epigraph-style", default: "caps")
  assert(style in ("caps", "quote"),
    message: "theme.epigraph-style must be \"caps\" or \"quote\", got " + repr(style))
  let pairs = if type(epigraphs) == str { ((epigraphs, none),) }
    else if type(epigraphs) == array and epigraphs.len() == 2 and type(epigraphs.first()) == str {
      ((epigraphs.first(), epigraphs.last()),)
    } else if type(epigraphs) == array { epigraphs.map(e => (e, none)) }
    else { epigraphs.pairs().map(((a, q)) => (q, a)) }
  if style == "quote" {
    align(left + horizon, pairs.map(((q, a)) =>
      [#tufte-quote(q, attribution: a, theme: theme) #v(theme.epigraph-gap)]).join())
  } else {
    let ep = role(theme, "epigraph")
    align(top + left, {
      set par(leading: ep.leading)
      for (i, (q, a)) in pairs.enumerate() {
        if i > 0 { v(ep.gap) }
        tight(styled(theme, "epigraph", q))
        if a != none { v(ep.attrib-gap); tight(styled(theme, "epigraph", a)) }
      }
    })
  }
}

// TOC ported from the prototype book's print-proven contents treatment.
// parts: ((title: "…", first-chapter: 1), …) drives the part dividers —
// data-driven where the prototype hardcoded chapter numbers.
//
// Layout contract (page-against-page vs the prototype's first-print PDF):
// - PART / APPENDICES headers sit at the outline margin: serif semibold,
//   0.16em tracking, caps, 1.3em above.
// - Entry rows are padded 2em in from those headers. Chapter/appendix
//   numbers right-align in their column via a two-space pad on single-char
//   prefixes (two ETbb spaces ≈ one digit).
// - Level-2 rows indent one prefix column deeper (entry.indented), upright,
//   1pt smaller. Appendices and unnumbered sections list no second tier.
// - Unnumbered entries (front sections, About the Author, Colophon, Index)
//   render italic with an empty prefix column; the first one after the
//   numbered body opens the backmatter group with a 1.2em separator gap.
// - theme.toc-pagenums: "ragged" (default) sets the folio right after the
//   title — Tufte contents style; "flush" pushes it to the line's right edge.
#let toc(theme, labels, parts: ()) = {
  let pagenums = theme.at("toc-pagenums", default: "ragged")
  assert(pagenums in ("ragged", "flush"),
    message: "theme.toc-pagenums must be \"ragged\" or \"flush\", got " + repr(pagenums))
  // ragged gap is literal NO-BREAK spaces (same advance as a space in the
  // print-proven fonts, so geometry parity holds): text never stretches
  // under justification, and the line breaker can never strand the folio
  // alone on a wrapped line — an overlong title breaks among its own
  // words instead
  let tc = role(theme, "toc")
  let folio-gap = if pagenums == "ragged" { "\u{a0}" * tc.folio-gap } else { h(1fr) }
  // sticky: a group header never widows at a page bottom — it always
  // travels with the entry that triggered it
  let group-header(title) = block(above: tc.group.above, sticky: true,
    styled(theme, "toc.group", title))

  // sticky: a chapter row never strands from its first section row —
  // the page break moves before the chapter instead
  show outline.entry.where(level: 1): set block(above: tc.l1.above, sticky: true)
  show outline.entry: it => context {
    let el = it.element
    // custom rendering forfeits the default show's link — re-add it
    let row(prefix, inner) = link(el.location(),
      pad(left: tc.indent, it.indented(prefix, inner, gap: tc.entry-gap)))
    if it.prefix() == none {
      // unnumbered sections keep their sub-heads out of the contents
      if it.level == 1 {
        // inclusive: false — .before() otherwise includes el itself (an
        // unnumbered heading), which would defeat the numbered-predecessor
        // test below and silently drop the gap
        let prior = query(selector(heading).before(el.location(), inclusive: false))
        if prior.len() > 0 and prior.last().numbering != none {
          // first unnumbered entry after the numbered body — open the
          // backmatter group with an empty spacer block
          block(above: tc.backmatter-gap, text(none))
        }
        row(" ", styled(theme, "toc.unnumbered", it.body()) + folio-gap + it.page())
      }
    } else {
      let prefix = plain-text(it.prefix()).trim(".")
      // appendix = rendered numbering starts with a letter (same detection
      // as chapter.typ). Appendix counters restart at 1 like chapters, so
      // they must dodge parts.find; they also list no second tier.
      let is-appendix = prefix.match(regex("^[A-Z]")) != none
      if it.level == 1 or not is-appendix {
        if it.level == 1 {
          let num = counter(heading).at(el.location())
          if is-appendix {
            if num.first() == 1 { group-header(labels.appendices) }
          } else {
            let hit = parts.find(p => p.first-chapter == num.first())
            if hit != none { group-header(hit.title) }
          }
        }
        // poor-man's right alignment: two spaces ≈ one digit width
        let padded = if prefix.len() == 1 { "  " + prefix } else { prefix }
        let lvl = if it.level == 1 { "toc.l1" } else { "toc.l2" }
        // prefix column matches the entry's size (only when the level sets one)
        let la = role-args(theme, lvl)
        let sz = if "size" in la { (size: la.size) } else { (:) }
        row(
          text(..role-args(theme, "toc.prefix"), ..sz, padded),
          styled(theme, lvl, it.body()) + folio-gap + it.page())
      }
    }
  }
  // Title rendered directly, not via outline(title:) — the class-level
  // chapter-opener rule would style the outline's title heading as an
  // opener and add its opener drop. toc.title-gap is calibrated, not derived:
  // it closes the measured title→first-entry distance page-against-page
  // with the prototype's first-print PDF (47.5pt at 11pt body; the
  // prototype routed its title through a generic h1 rule whose heading
  // block spacing tuftelike's flow doesn't otherwise reproduce).
  styled(theme, "toc.title", labels.contents)
  v(tc.title-gap)
  outline(title: none, depth: 2)
}
