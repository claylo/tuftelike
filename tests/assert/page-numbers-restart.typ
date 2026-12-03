// page-numbers: "restart" makes chapter 1 page 1, whatever precedes it.
#import "@local/tuftelike:0.1.0": *
#show: book.with(title: "Restart", dedication: "For the count.", page-numbers: "restart")
#show: begin-chapters
= One <one>
Body.

#context {
  let loc = query(<one>).first().location()
  assert(loc.page() > 1)
  assert(counter(page).at(loc).first() == 1,
    message: "restart numbering: chapter 1 should be page 1")
}
