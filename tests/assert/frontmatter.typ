// Front-matter pages compile in every shape: both epigraph styles, every
// epigraph and dedication input form, and a copyright page with all of its
// pieces and with almost none.
#import "@local/tuftelike:0.1.0": *
#let theme = resolve-theme((:))
#let quote-theme = resolve-theme((epigraph-style: "quote"))
#let paper = resolve-paper("crown-quarto")
#let fm = frontmatter-page.with(paper, "screen")

#for th in (theme, quote-theme) {
  fm(epigraph-page(th, "A lone line."))
  fm(epigraph-page(th, ("A quote.", "Its Author")))
  fm(epigraph-page(th, ("One.", "Two.", "Three.")))
  fm(epigraph-page(th, ("First Author": "First quote.", "Second Author": "Second quote.")))
}

#fm(dedication-page(theme, "For one."))
#fm(dedication-page(theme, ("For one.", "For another.")))
#fm(dedication-page(theme, ("A. Author": "For one.", "B. Author": "For another.")))

#fm(copyright-page(theme,
  copyright: (year: "2026", holders: "A. Author", release-line: "First edition, 2026",
    disclaimer: [No warranty.], extra: [A note from the author.],
    isbn: (paperback: "978-1-0000-0000-9")),
  publisher: (name: "Example Press", address: "1 Example Street", website_url: "example.org")))
#fm(copyright-page(theme, copyright: (holders: "A. Author")))
#fm(copyright-page(theme, publisher: "Example Press"))

// the copyright page reads the publisher label
#fm(copyright-page(theme, publisher: "Example Press", labels: resolve-labels((published-by: "Verlag"))))
