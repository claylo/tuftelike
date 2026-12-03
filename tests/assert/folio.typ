// Filler-page detection for running heads (breaks.typ is-filler-page).
// Print media, three chapters:
//   One    1 page, ends on a recto  -> a blank verso follows it
//   Two    2 pages, ends on a verso -> no filler; that verso keeps its head
//   Three  after a part divider     -> the verso behind the divider is blank
#import "@local/tuftelike:0.1.0": *
#show: book.with(title: "Folio", target: "print")
#show: begin-chapters

#chapter-break("odd")
= One <one>
Body.

#chapter-break("odd")
= Two <two>
Body.
#pagebreak()
Second page of Two. <two-end>

#chapter-break("odd")
#part-divider("II", "Later")
#chapter-break("odd")
= Three <three>
Body.

#context {
  let pg(l) = query(l).first().location().page()
  let one = pg(<one>)
  let two = pg(<two>)
  let three = pg(<three>)
  let divider = query(<divider-page>).first().location().page()
  // every opener and the divider start on a recto
  assert(calc.odd(one) and calc.odd(two) and calc.odd(three) and calc.odd(divider))
  // One is a single recto, so the verso before Two is filler
  assert(two == one + 2)
  assert(is-filler-page(one + 1), message: "blank verso after a one-page chapter")
  assert(not is-filler-page(one), message: "an opener is not filler")
  // Two ends on a verso that faces the divider: content, not filler
  assert(divider == two + 2)
  assert(not is-filler-page(two + 1), message: "content page facing a divider keeps its head")
  // the verso behind the divider is filler
  assert(three == divider + 2)
  assert(is-filler-page(divider + 1), message: "blank verso behind a part divider")
  assert(not is-filler-page(divider) and not is-filler-page(three))
}
