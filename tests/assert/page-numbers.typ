// page-numbers: "continuous" (the default) counts every leaf from the
// first, so chapter 1 carries its physical page number.
#import "@local/tuftelike:0.1.0": *
#show: book.with(title: "Continuous", dedication: "For the count.")
#show: begin-chapters
= One <one>
Body.

#context {
  let loc = query(<one>).first().location()
  assert(loc.page() > 1)
  assert(counter(page).at(loc).first() == loc.page(),
    message: "continuous numbering: chapter 1 should carry its physical page number")
}
