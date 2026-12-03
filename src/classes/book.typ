#import "@preview/marginalia:0.3.1" as marginalia
#import "../geometry.typ": resolve-target, page-size, marginalia-config
#import "../themes.typ": resolve-theme
#import "../labels.typ": resolve-labels
#import "../typography.typ": base-style
#import "../chapter.typ": chapter-heading-rules, part-divider
#import "../frontmatter.typ": frontmatter-page, title-page, copyright-page, dedication-page, epigraph-page, toc
#import "../runners.typ": folio
#import "../backmatter.typ": references
#import "../notes.typ": footnote-transform

#let book(
  paper: "crown-quarto", media: auto, page-count-range: auto,   // auto = printer default band
  binding: "perfect", target: auto, targets: (:),   // build targets: see geometry.typ resolve-target
  title: none, subtitle: none, authors: (), publisher: none, release: none,
  copyright: (:), dedication: none, epigraphs: none,
  front: (:),                  // (introduction: content, preface: content, acknowledgments: content)
  parts: (), alt-runners: (:),
  icons: (:), icon-levels: (3,),   // keyword→icon map, and the heading levels (2, 3) that use it
  number-levels: (2,),             // heading levels (2, 3) that print their section number
  page-numbers: "continuous",      // or "restart": chapter 1 opens as page 1 (see begin-chapters)
  theme: (:), presets: (:), theme-preset: auto, labels: (:), bib: none, bib-visible: true,
  footnotes-as-sidenotes: auto,   // auto: sidenotes unless the paper has no note column
  doc,
) = {
  let tg = resolve-target(target: target, targets: targets, media: media, paper: paper,
    binding: binding, theme-preset: theme-preset, page-count-range: page-count-range)
  let media = tg.media
  let paper = tg.paper
  let theme = resolve-theme(theme, presets: presets, preset: tg.theme-preset)
  let labels = resolve-labels(labels)
  let mc = marginalia-config(paper, media, page-count-range: tg.page-count-range, binding: tg.binding)
  let fas = if footnotes-as-sidenotes == auto { paper.note-col > 0mm } else { footnotes-as-sidenotes }
  let ps = page-size(paper, media)
  let note-ext = paper.note-col + paper.note-gap

  // NOTE: `author: authors` (not `authors.join(", ")` per the plan draft) —
  // document.author rejects `none`, and Typst's array.join() on an EMPTY
  // array returns `none` (not ""), so the default `authors: ()` crashed
  // `set document(...)` with "expected string or array, found none" before
  // a single word of content rendered. document.author natively accepts an
  // array of strings (multi-author case shows correctly in PDF metadata),
  // so passing the array through is both the fix and the more correct
  // mapping. Verified: authors: () and authors: ("A", "B") both compile.
  set document(title: if title == none { none } else { title }, author: authors)
  show: marginalia.setup.with(..mc)
  set page(width: ps.width, height: ps.height,
    fill: if media == "screen" { theme.screen-bg } else { none },
    header: folio(theme, note-ext: note-ext, media: media, alt-runners: alt-runners), header-ascent: 30%)
  show: base-style.with(theme, labels, note-ext, media: media)
  show: chapter-heading-rules.with(theme, labels, note-ext, icons: icons, icon-levels: icon-levels, number-levels: number-levels)
  // MUST precede all content: ordering-sensitive (spike finding c)
  show: d => if fas { footnote-transform(theme, d) } else { d }
  // helpers read this via current-theme()/current-labels()/current-target() — never thread it
  state("tuftelike").update((media: media, paper: paper, theme: theme,
    labels: labels, parts: parts, target: tg.name, binding: tg.binding,
    page-numbers: page-numbers))

  // front matter sequence (print-proven order). In print the title,
  // contents, and dedication each open on a recto, with the copyright page
  // on the back of the title — so an epigraph goes on the verso FACING the
  // title, behind a blank first leaf (the first printing's arrangement).
  // Front pages carry no page numbering, so the blanks stay bare (see
  // runners.typ folio()).
  let recto() = if media == "print" { pagebreak(to: "odd", weak: true) }
  let frontmatter-page = frontmatter-page.with(config: mc)
  if epigraphs != none {
    if media == "print" { frontmatter-page(paper, media, []) }
    frontmatter-page(paper, media, epigraph-page(theme, epigraphs))
  }
  recto()
  frontmatter-page(paper, media, title-page(theme, title: title, subtitle: subtitle,
    authors: authors, release: release, publisher: publisher))
  // skip the copyright page entirely when there is nothing to put on it
  // (a minimal book(title: …) render otherwise shows a blank page)
  if copyright != (:) or publisher != none {
    frontmatter-page(paper, media, copyright-page(theme, copyright: copyright, publisher: publisher, labels: labels))
  }
  recto()
  frontmatter-page(paper, media, toc(theme, labels, parts: parts))
  if dedication != none {
    recto()
    frontmatter-page(paper, media, dedication-page(theme, dedication))
  }
  for (name, body) in front.pairs() {
    frontmatter-page(paper, media, { heading(numbering: none, level: 1, upper(name.first()) + name.slice(1)); body })
  }

  doc

  if bib != none { references(bib, hidden: not bib-visible) }
}
