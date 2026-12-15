// CV template. The content comes from cv.yaml; this file only decides the look.
//
// The site build (src/pages/CV_EN.pdf.ts) passes the data that cv.ts already
// validated as JSON in `sys.inputs.cv`, so the PDF and the CV page render the
// very same values. Without that input, as in a standalone
// `typst watch src/cv/cv.typ --font-path src/cv/fonts`, it reads cv.yaml.
#let cv = if "cv" in sys.inputs { json(bytes(sys.inputs.cv)) } else { yaml("cv.yaml") }

// Brand colours from src/styles/global.css (light theme). `muted` is a little
// darker than --fg-muted to keep small grey text readable on white paper.
#let ink = oklch(16%, 0.01, 255deg)
#let muted = oklch(45%, 0.01, 255deg)
#let accent = oklch(52%, 0.14, 38deg)
#let hairline = oklch(82%, 0.012, 85deg)

// The Plex TTFs name their 500 and 600 weights as families of their own,
// so those weights are chosen by family name rather than by `weight`.
#let sans = "IBM Plex Sans"
#let sans-medium = "IBM Plex Sans Medm"
#let sans-semibold = "IBM Plex Sans SmBld"
#let mono = "IBM Plex Mono"

#let skills = cv.skills.map(group => group.items).flatten()

#set document(
  title: cv.name + " – CV",
  author: cv.name,
  description: cv.title + ", " + cv.location,
  keywords: (cv.title,) + skills,
)

#set page(
  paper: "a4",
  margin: (x: 19mm, top: 17mm, bottom: 18mm),
  footer: context {
    let pages = counter(page).final().first()
    if pages > 1 {
      set text(font: mono, size: 7.5pt, fill: muted)
      align(right)[#cv.name · #counter(page).display() / #pages]
    }
  },
)

// ATS parsers and screen readers read the text layer glyph by glyph:
// ligatures and hyphenation would split keywords such as "Prometheus"
// or "microservices" into fragments, so both are off.
#set text(
  font: sans,
  size: 10pt,
  fill: ink,
  lang: "en",
  ligatures: false,
  hyphenate: false,
)
#set par(justify: false, leading: 0.62em, spacing: 0.9em)
#set list(marker: text(fill: accent)[•], indent: 1pt, body-indent: 7pt, spacing: 0.55em)
#show link: set text(fill: ink)

#show heading: set text(font: sans-semibold, fill: ink)
#show heading.where(level: 1): set text(size: 25pt)
#show heading.where(level: 1): set block(above: 0pt, below: 7pt)
#show heading.where(level: 2): it => block(
  width: 100%,
  above: 17pt,
  below: 9pt,
  inset: (bottom: 4pt),
  stroke: (bottom: 0.6pt + hairline),
  text(size: 11pt, fill: accent, tracking: 0.03em, it.body),
)
#show heading.where(level: 3): set text(size: 10.5pt)
#show heading.where(level: 3): set block(above: 0pt, below: 0pt)

#let period(entry) = str(entry.start) + " – " + str(entry.end)

#let separator = pdf.artifact(text(fill: hairline)[#h(5pt)|#h(5pt)])

// Every entry is one left-aligned column: heading, then "where | when".
// Text extraction in ATS parsers groups text by position on the page, so a
// right-aligned date column would be read after the entries it belongs to.
#let entry(title, place, item, above: 0pt, body) = block(above: above, breakable: false, {
  heading(level: 3, bookmarked: false, title)
  block(above: 4pt, below: 6pt, par(text(fill: muted, {
    text(font: sans-medium, place)
    separator
    text(font: mono, size: 9pt, period(item))
  })))
  body
})

// ---------------------------------------------------------------------------

= #cv.name

#text(font: sans-medium, size: 12pt, fill: accent, cv.title)

#block(above: 9pt, par(text(size: 9pt, fill: muted, {
  cv.location
  separator
  link("mailto:" + cv.email, cv.email)
  for item in cv.links {
    separator
    link(item.url, item.label)
  }
})))

#if cv.at("summary", default: none) != none [
  == Profile
  #cv.summary
]

== Experience

#for (index, job) in cv.experience.enumerate() {
  entry(job.role, job.company, job, above: if index == 0 { 0pt } else { 13pt }, list(..job.highlights))
}

== Skills

// One paragraph per group, label and skills on the same line, so each skill
// is read together with its group.
#for group in cv.skills {
  par(spacing: 0.6em)[#text(font: sans-semibold, group.label + ":") #group.items.join(", ")]
}

== Education

#for (index, item) in cv.education.enumerate() {
  entry(item.degree, item.school, item, above: if index == 0 { 0pt } else { 11pt }, none)
}
