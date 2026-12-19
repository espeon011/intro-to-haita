#import "@preview/haita:0.4.0": *

#set text(lang: "ja")

#let site-title = link(<home>, {
  html.span(
    class: "block p-4 text-xl font-bold text-center dark:text-white no-underline",
  )[My Book]
})

#book(
  // base-url: "https://username.github.io/haita",
  base-url: "https://espeon011.github.io/intro-to-haita",
  html-renderer: new-hamber.html-renderer.with(
    sidebar-image: site-title,
  ),
  paged-renderer: (..args) => {
    show text.where(font: "lato"): set text(font: "Noto Serif CJK JP")
    show text.where(font: "lete sans math"): set text(font: "New Computer Modern Math")
    new-hamber.paged-renderer(..args)
  },
  title: "My Book",
  lang: "ja",
  tree: (
    chapter("index", content: include "index.typ"),
    chapter("monte-carlo-pi", content: include "monte-carlo-pi.typ"),
    chapter("other-packages", content: include "other-packages.typ"),
  ),
)
