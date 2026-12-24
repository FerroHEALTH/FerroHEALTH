---
paths: ["website/**", "assets/**", "scripts/site/**"]
---

# The site

Two parts, assembled by `scripts/site/assemble.sh` and published by
`.github/workflows/pages.yml`: the site's own pages at <https://ferrohealth.eu/>,
and the family book at <https://ferrohealth.eu/docs/>
([its own section below](#the-family-book)). Both are drawn with
`@ferrohealth/site`, the package every public site of the family is built
with: the colours, the style sheet, the typeface, the parts of a page and of a
drawing, the build command, the check and the book's theme. It lives in FerroUI
(`site/README.md` there), and `website/package.json` pins one file of a
FerroUI release, held by the checksum in the lock file.

## Hard rules

- **Nothing loads from another origin, and no page runs a script.** The
  policy the package writes into each page allows neither, in a
  `<meta http-equiv>` because GitHub Pages sets no response headers. That means
  no analytics, no CDN and no hotlinked image. A product's mark is a committed
  copy under `website/site/public/assets/products/`, with its source recorded in
  the README there.
- **What the package draws is changed in the package.** A colour, a part, the
  bar or the typeface is an issue and a pull request in FerroUI, never a copy
  here. `website/site/site.css` holds only what this site draws beyond it: the
  week, the list of products and the map. A style attribute and a `<style>`
  element are refused by the policy and by the check.
- **Little text, and no fact without a place** (owner, 2026-12-24). The top of a
  page is one sentence, a drawing and a few plain lines; tables below it hold
  the rest. The words are plain for a reader who is no developer. A drawing
  shows how a product works, and a page never shows a screenshot, because a
  screen changes with a release. A fact that leaves a page gets a named place
  first, on another page or in a book.
- **An address never goes.** `website/site/addresses.txt` lists every address
  the site has served, with the anchors other sites link to, and the assembly
  fails when one no longer answers. A page that moves keeps its old address.
- **A diagram is a file in `assets/diagrams/`, loaded with `<img>`.** It carries
  its palette as literal values and swaps them on `prefers-color-scheme` inside
  the file, which is what lets the same file serve the page, a product README,
  and a slide. That `<style>` is inside the image document, so the page's CSP
  does not reach it. The architecture diagram is drawn by
  `scripts/diagrams/ferrohealth-architecture.py` from declared boxes and
  edges, and the script refuses to draw a box on a box, a line through a box,
  two lines crossing or a label on anything. Edit the declarations, regenerate,
  and never the SVG. `assets/diagrams/README.md` carries the conventions and
  the raster command.
- **A product is a row in `website/site/products.js`.** The home page, the
  products page and the table of releases all read it. A planned product, one
  with a repository and no release, is not in it; the page says in words what it
  is for. When a product's domain starts to serve a page, its `site` moves from
  the repository to the domain.
- **A shared library is never a product.** FerroAUDIT, FerroUI and FerroSYS are
  built into the products, and none of them runs on its own. They have their own
  page (`/libraries/`), no product hue and no mark, and no row in the table of
  releases, and they never count toward a number of products. Their `LICENSE`
  is linked on the licence page (`scripts/checks/licence-links.sh`). The diagram
  draws them in a band outside the instance frame with no edges, and its
  generator refuses an edge into one.
- **Each product is described in its own lane.** The page, the book and the
  diagram follow `.claude/memory/family-architecture.md`: FerroEHR is the
  openEHR CDR and serves no FHIR, OMOP, federation or IHE profile; FHIR, OMOP
  and clinical HL7 Version 2 are FerroBRIDGE's; federation is FerroFED's, which asks
  FerroPIX who a patient is and keeps no identity of its own; identity and the
  IHE profiles are FerroPIX's; terminology is FerroTERM's. A product that
  needs another's function calls it as a client, and the copy says so.
- **FerroFORMS is paused, and listed.** The owner holds `ferroforms.eu` and the
  page keeps its card, its row and its licence link. Where the page or the
  book describes its status, it says the product is paused; it is never
  counted among the seven products and never removed.
- **No hand-typed version, and no hand-typed status.** A fact a product moves is
  read from `website/site/figures.json`: its latest release, the day of it and
  the last push, and what the badges of its CI say. `ferrohealth-site figures`
  reads them again at every assembly. The committed value is real, so an
  assembly without a network still makes a true page, and
  `.github/workflows/refresh.yml` moves it through a pull request. A specification
  version, a database version, a FHIR release name or a crate list is not read
  and so is not typed: the page names the standard and links the product's site.
  `scripts/checks/no-typed-version.sh` fails the build on a version-like token in
  the pages, the diagram and the book.
- **The EHDS page shows measurements, never claims** (owner, 2026-11-25).
  `/ehds/` says what each product has built for Regulation (EU) 2025/327,
  against which article, and links what measures it. Every figure is a
  product's own CI-written shields.io endpoint badge, listed in
  `website/site/measures.js` with the pass list or self-assessment behind it;
  the words come from its label, which carries the pin, and prose carries no
  count. It uses
  the badges' words (self-tested, self-assessed) and never says certified,
  compliant, conformant, approved or ready, because no EHR system can claim
  EHDS conformity before the implementing acts, the testing environment of
  Art 40 and the conformity route of Art 30, 39 and 41 apply. A shared
  library's badges appear under the product that records with it, never on
  a card of their own.
- **Addresses inside the site start at its root** (`/products/`), so the check
  resolves them against the assembled site. Product links are absolute, because
  they point at another domain.
- **A licence link points at the licensed product's own `LICENSE`.** The
  Business Source License 1.1 is a template, and a generic copy of it carries an
  empty Additional Use Grant and no Change Date. The terms live in each product
  repository's `LICENSE`, so `/licence/` links every product's and states in place
  what is free and what needs a commercial licence.
  `scripts/checks/licence-links.sh` fails the build on a boilerplate link and on
  a product the page names without linking its licence.
- **Every local link resolves.** `scripts/checks/internal-links.sh` runs in CI
  over the assembled site and covers hrefs, srcs, and same-page fragments.
  `scripts/checks/family-links.sh` opens every link to a FerroHEALTH site or
  repository once a week (`links.yml`) and files the dead ones.

## The family book

`website/book/` is an mdBook, served at `/docs/`. It holds what is about the
family or about Cadasto B.V. as manufacturer of every product, once, and the
product books link it.

### What belongs in it

- **Family- and manufacturer-level material only.** The manufacturer, the
  security policy, the post-market procedure, the CRA's manufacturer side, the
  EHDS EHR system that FerroEHR and FerroBRIDGE form together, licensing and
  trademarks, and how the products fit together. A page belongs here when its
  text holds for every product it names.
- **A product's own pages stay in the product's book**, which links this
  book for the rest: its installation, configuration and API, its risk
  assessment, its Annex II user information, its registers, its support
  table. Where products differ on a point a family page covers, the page says
  which product does what, and never stretches one product's fact to the
  others.
- **A new product links this book** from its own book, `SECURITY.md` and
  `CONTRIBUTING.md`; it does not copy a family page.
- **The page addresses are fixed.** Product books and release notes link
  `manufacturer.html`, `security.html`, `post-market.html`, `cra.html`,
  `ehds/intended-purpose.html`, `ehds/shared-responsibility.html`,
  `ehds/information-sheet.html`, `ehds/instructions-for-use.html`,
  `ehds/readiness.html`, `ehds/technical-documentation.html`,
  `licensing.html` and `architecture.html`. Each product's release lane
  fetches the information sheet and the instructions for use from this
  repository at the commit it pins, checks the page's `Revised` line against
  the date it pins, and appends its own per-release facts under the page's
  last heading, "This copy", so those two pages keep that heading last. A page that moves leaves an
  `[output.html.redirect]` entry in `book.toml`, and a reworded heading is
  checked for links to its old anchor in the product books.

### Its rules

- **Same origin, and no 'unsafe-inline'.** mdBook writes inline theme and
  sidebar scripts into every page, so the policy of the site's own pages
  cannot hold there. `scripts/site/book-csp.sh` runs after the build and
  gives each page its own `<meta>` policy, first in `<head>`, that names every
  inline script and every style attribute by SHA-256 (style attributes with
  `'unsafe-hashes'`), including the style values mdBook's scripts set. Nothing
  else inline runs. `scripts/checks/csp.sh` holds every page of the site to
  that, the site's own pages included.
- **The theme is the package's, and nothing is remote.** `ferrohealth-site book`
  writes the colours and the typeface into the staged theme, the playground is
  off, and no preprocessor that loads from a CDN (MathJax, a hosted Mermaid) is
  added. The mark and the diagram are read from the site root, and the favicon
  is staged in from `assets/brand/` at build time, so the artwork keeps one copy.
- **The toolchain is pinned** in `scripts/site/toolchain.sh` at FerroEHR's
  versions, and `assemble.sh` refuses another mdbook.
- **Every page is dated.** Line 3 of each page is `Revised YYYY-MM-DD.`, and
  `revisions.md` lists every revision, newest first, so a product release can
  name the revision it relies on. A change to what a page states is a new
  revision on both; `scripts/checks/book-revisions.sh` holds them in step.
- **Law citations point at the published text.** A quotation is verbatim
  from the Official Journal, cited by article and linked to its EUR-Lex ELI
  page; this repository carries no law corpus, and each page's warning box
  says the texts are vendored in FerroEHR under `docs/law/`. Never
  "compliant", "certified" or "conformant": say what the manufacturer does
  and what the deploying organisation must still do.
- **No typed product version**, as on the site's own pages:
  `scripts/checks/no-typed-version.sh` covers the book's pages.
- **Its checks:** `mdbook-lint lint website/book/src` (warnings fail; the
  disabled rules and their reasons are in `.mdbook-lint.toml`),
  `scripts/checks/book-revisions.sh`, `scripts/checks/internal-links.sh`,
  `scripts/checks/csp.sh`, and `lychee --offline --include-fragments` over
  the assembled site.

## The brand

`assets/brand/README.md` is the authority. Two rules reach the page:

- FerroHEALTH owns iron and steel. Each product owns its hue, and the page
  spends a product hue only where that product is named: its drawing, its
  mark, its box on the map. The mark carries the four strokes only; FerroPIX, FerroFED and FerroTASK have no stroke,
  released or not, because they frame the data path and are not on it.
- Every product's hue in `assets/brand/tokens.css` is copied verbatim from
  that product's own `tokens.css`. When a product changes its palette, copy
  the new value; never eyeball a near match. A new hue is chosen with
  `scripts/brand/hue-distance.py` and recorded with its numbers in
  `assets/brand/README.md` before it goes into the product's `tokens.css`.

## Scope

The site says what each product does and how they fit together, and
the family book says what holds for all of them. Anything a
product's own site should say belongs there. Adding a benchmark table, a
conformance grid, or an API reference here duplicates a page that is already
generated from evidence in the product's repository, and the copy here would go
stale within a release. The EHDS page is the one exception, by the owner's decision: it reads
the products' own EHDS badges at assembly time, so nothing in it is copied
and nothing goes stale.
