// Running-head titles (runners.typ runner-title): which heading a page's
// running head names. Recto heads pass levels (1, 2); verso heads (1,).
#import "@local/tuftelike:0.1.0": *
#show: book.with(title: "Runners")
#show: begin-chapters

= One <one>
== First Section
Body.

#pagebreak()
= Two <two>
Body, and no section yet.

#pagebreak()
The top of this page still belongs to the chapter.

== Mid-Page Section <mid>
Body.

== A Long Title (With an Aside) <long>
Body.

#context {
  let pg(l) = query(l).first().location().page()
  // nothing to name before the first heading
  assert(runner-title(1, levels: (1, 2)) == none)
  // a chapter that has not reached a section names the chapter — not the
  // previous chapter's last section
  assert(runner-title(pg(<two>), levels: (1, 2)) == "TWO",
    message: "previous chapter's section leaked into this chapter's running head")
  // a section that opens part-way down a page names that page; with two
  // on the page, the last one wins
  assert(pg(<mid>) == pg(<long>) and pg(<mid>) == pg(<two>) + 1)
  assert(runner-title(pg(<mid>), levels: (1, 2)) == "A LONG TITLE (WITH AN ASIDE)",
    message: "a section opening mid-page did not name its page")
  // alt-runners shortens by the heading's own text
  assert(runner-title(pg(<mid>), levels: (1, 2),
    alt-runners: ("A Long Title (With an Aside)": "A Long Title")) == "A LONG TITLE")
  // verso heads carry the chapter only
  assert(runner-title(pg(<mid>)) == "TWO")
}
