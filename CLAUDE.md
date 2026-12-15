# CLAUDE.md

**FerroHEALTH** is the family name for a set of pure-Rust health-data servers, and
this repository is the family site at <https://ferrohealth.eu> plus the shared
brand. It ships no product code. The family is seven products, each its own
server, image and repository, reaching the others only over a published
protocol, and none a compile-time dependency of another
(`.claude/memory/family-architecture.md` is the owner's statement of it):
[FerroEHR](https://github.com/FerroHEALTH/FerroEHR) (the openEHR Clinical Data
Repository, reached over openEHR ITS-REST and AQL),
[FerroBRIDGE](https://github.com/FerroHEALTH/FerroBRIDGE) (openEHR to HL7 FHIR
through FHIRconnect and to the OMOP Common Data Model through OMOCL, and
clinical HL7 Version 2 messages mapped in through HL7's Version 2 to FHIR guide),
[FerroFED](https://github.com/FerroHEALTH/FerroFED) (the federation gateway),
[FerroPIX](https://github.com/FerroHEALTH/FerroPIX) (the Master Patient Index
with the IHE identity profiles; it publishes its identity crates and runs as a
released server, and `ferropix.eu` serves its site),
[FerroTERM](https://github.com/FerroHEALTH/FerroTERM) (the HL7 FHIR
terminology server),
[FerroTASK](https://github.com/FerroHEALTH/FerroTASK) (task planning and
decision support: work plans to FerroHEALTH's Task Planning draft and
decision modules to its CDS draft, CDS Hooks for an EPD, and a client of any
openEHR CDR over ITS-REST; a released server whose domain `ferrotask.eu`
serves no page yet, so the site shows it as text) and
[FerroSMART](https://github.com/FerroHEALTH/FerroSMART) (the SMART App
Launch 2.x authorization server, a product again by the owner's decision of
2026-11-17 and a released server; its repository also publishes the
`ferrohealth-smart`, `ferrohealth-authz` and `ferrohealth-session` crates
every product checks its callers with, each on its own tags, so
`render-releases.sh` reads FerroSMART's release from the server's
`ferrosmart-v*` tags; its hue is its yellow, `#78350F` on a light ground and
`#FBBF24` on a dark one). A product stays in its own lane: FerroEHR implements no
FHIR, OMOP, federation or IHE profile, and when a product needs another's
function it calls that server as a client.
[FerroFORMS](https://github.com/FerroHEALTH/FerroFORMS) (an openEHR form
builder and renderer, `ferroforms.eu`) is paused: the site keeps its listing
and says so where it describes its status. Ferro is *ferrum*, iron, which Rust is an oxide of.

The products are built from three **shared libraries**, which are not
products and never appear in a product list, card, count or the status table:
[FerroAUDIT](https://github.com/FerroHEALTH/FerroAUDIT) (`ihe-atna` and
`ehds-logging`, the whole audit trail and the EHDS access record),
[FerroUI](https://github.com/FerroHEALTH/FerroUI) (`ferrohealth-ui`, the
components of every console, and every console is server-rendered since
FerroUI 0.6, owner 2026-10-29, FerroUI #510) and
[FerroSYS](https://github.com/FerroHEALTH/FerroSYS) (the `ferrohealth-*`
crates, each released on its own tag: the system plumbing every product
shares; never a control plane or a central service). The page gives
them their own section, and the diagram a band outside the instance frame
with no edges. The protocol clients and models a product publishes for the
others (`fhir-types` and `ferrobridge-term` from FerroBRIDGE, `ihe-iti` and
`nl-generic-functions` from FerroPIX, the `openehr-*` crates from FerroEHR,
the `ferrohealth-smart`, `-authz` and `-session` crates from FerroSMART) stay
with the product that publishes them.

The site also publishes the **family book** at <https://ferrohealth.eu/docs/>:
the pages that hold for every product and for Cadasto B.V. as their
manufacturer (the manufacturer, security, post-market, the CRA's manufacturer
side, the EHDS EHR system, licensing and trademarks, how the products fit
together), written once. Each product's book keeps only what is about that
product and links this one; a new product links it and never copies a page.

Write all prose (the page, the READMEs, comments, commits, PRs, issues) to
`.claude/rules/writing-style.md`. It is copied from FerroTERM and the two stay
in step.

## Repo map

- `website/landing/`: the page. `index.html`, `style.css`, `404.html`,
  `robots.txt`, `sitemap.xml`, `.well-known/security.txt`, `CNAME`, and
  `assets/products/` (a copy of each product's own mark, with provenance in the
  README there).
- `website/book/`: the family book (mdBook), built into `/docs/`.
  `book.toml`, `src/` (one page per family topic, `SUMMARY.md`,
  `revisions.md`), and `theme/` (the brand recolour and the empty
  `fonts/fonts.css` that keeps mdBook's web fonts out).
- `assets/brand/`: the FerroHEALTH mark, the icon and lockup variants, the
  favicon set, the social cards, the GitHub avatar, and `tokens.css`.
  `assets/brand/README.md` is the brand authority.
- `assets/diagrams/`: the architecture diagram as one self-contained,
  theme-adaptive SVG plus its raster. The page loads it with `<img>`, so there
  is one copy of the artwork and it can be used outside this site. The SVG is
  drawn by `scripts/diagrams/ferrohealth-architecture.py`.
- `scripts/site/assemble.sh`: builds the site the way GitHub Pages serves it,
  the book included. `scripts/site/toolchain.sh` pins mdbook, mdbook-lint and
  lychee at FerroEHR's versions, and `scripts/site/book-csp.sh` gives each
  book page its hashed Content-Security-Policy.
  `scripts/site/render-releases.sh` fills every figure a product moves, from the
  GitHub API, and is shared with the refresh workflow.
- `scripts/diagrams/`: the diagram generator. Boxes and edges are declared;
  the script asserts no overlap, no crossing and no label on anything before it
  writes. `scripts/brand/hue-distance.py` scores a product hue against the
  palette, which is how a new hue is chosen.
- `scripts/checks/`: `internal-links.sh` (every local link in the assembled site
  resolves), `writing-style.sh` (the mechanical tells), `svg-first.sh` (a raster
  where the vector exists), `licence-links.sh` (a licence link points at a
  product's own `LICENSE`), `no-typed-version.sh` (no version outside a
  rendered marker, in the page, the diagram and the book), `diagram-generated.sh`
  (the committed SVG is what the generator draws), `csp.sh` (every assembled
  page carries a same-origin policy naming all its inline code) and
  `book-revisions.sh` (every book page is dated, and `revisions.md` agrees),
  `db-transport.sh` (every committed PostgreSQL connection is TLS with
  `sslmode=verify-full`, loopback aside), and `ehds-tracker.sh` (the EHDS readiness source says planned about no
  closed work, reading each issue from its own repository).
- `scripts/render/ehds-pages.sh`: renders the EHDS readiness record and the
  technical documentation index of the family book from
  `website/book/ehds.yaml`; `--check` is the CI diff.
- `scripts/gh/`: the tracker helpers. `fields.sh` sets the issue type and the
  `Priority` and `Effort` fields, `labels.sh` bootstraps the label set, and
  `rel.sh` sets sub-issue and dependency edges.
- `TRADEMARKS.md`: the brand terms (the artwork and the product names).
- `.github/workflows/`: `ci.yml` (workflows, shell, prose, versions),
  `pages.yml` (assemble, check, deploy from main every six hours and on push),
  `refresh.yml` (re-render the committed fallbacks, move the family lane's
  pins, open one pull request, auto-merge once a maintainer approves its
  held runs), `family-e2e.yml` (the family
  end-to-end lane, which `ci.yml` calls for a change that reaches it, with one
  issue for a red run outside a pull request) and
  `pin-freshness.yml` (one issue per product image pin behind its latest
  release, weekly).

## Build and check

```bash
mdbook-lint lint website/book/src         # the pinned tools: scripts/site/toolchain.sh
scripts/site/assemble.sh _site
scripts/checks/internal-links.sh _site
scripts/checks/csp.sh _site
lychee --offline --include-fragments --root-dir "$PWD/_site" './_site/**/*.html'
scripts/checks/book-revisions.sh
scripts/checks/db-transport.sh --self-test && scripts/checks/db-transport.sh
scripts/render/ehds-pages.sh --check
scripts/checks/ehds-tracker.sh --self-test && scripts/checks/ehds-tracker.sh
scripts/checks/writing-style.sh
scripts/checks/svg-first.sh
scripts/checks/licence-links.sh
scripts/checks/no-typed-version.sh
scripts/checks/diagram-generated.sh
shellcheck --severity=style .claude/hooks/*.sh scripts/**/*.sh
python3 -m http.server -d _site 8000
```

Look at the page and the book before calling them right: light and dark, wide
and narrow.

## IMPORTANT hard rules

- **Family rules carried in `.claude/memory/` (index `MEMORY.md`).** A removal
  aid (a named refusal of a removed or renamed config key, flag, env variable,
  route or format) lives exactly one release and the next release deletes it
  fully; no legacy support is ever kept (owner hard rule 2026-11-09,
  `no-compat-shims.md`). Build the proper solution even when it breaks an API
  and moves the minor version (owner 2026-11-08, `no-half-solutions.md`). A
  production value map goes only through the terminology server, never an
  embedded copy (owner 2026-11-09, `terminology-via-server.md`). Where the
  EHDS Regulation conflicts with an openEHR or other standard's text, the
  Regulation wins, and EHDS work is never reverted to pass a conformance row
  (owner 2026-11-09, `ehds-above-openehr.md`).
- **Nothing loads from another origin.** The page's CSP is `default-src 'self'`,
  carried in a `<meta http-equiv>` because GitHub Pages sets no response
  headers. No web font, no analytics, no CDN, no hotlinked image, no inline
  `<style>` and no `style=` attribute. The book holds the same origin rule;
  mdBook's own inline scripts and style attributes run only because each page's
  policy names them by SHA-256, written by `scripts/site/book-csp.sh`, never
  through `'unsafe-inline'` (`.claude/rules/site.md` § The family book).
- **The family book holds family- and manufacturer-level material only.** A
  page belongs there when its text holds for every product it names; where
  products differ, it says which product does what. A product's own pages
  stay in its book and link the family book. Its page addresses are fixed,
  every page carries `Revised YYYY-MM-DD.` with a row in `revisions.md`, and
  a law citation quotes the Official Journal and links EUR-Lex (the vendored
  corpus is FerroEHR's `docs/law/`).
- **Never type a version or a status.** A fact a product moves (its latest
  release, the release date, the last push, whether it has a repository at all)
  carries a `data-rel`, `data-rel-date`, `data-pushed` or `data-repo`
  marker and is filled by `scripts/site/render-releases.sh` from
  that product's repository. Every figure in the EHDS section is a product's
  own CI badge behind a `data-badge` and `data-badge-label` marker, and the
  section never says certified, compliant, conformant or ready
  (`.claude/rules/site.md`). The committed value is real, and
  `.github/workflows/refresh.yml` moves it through a pull request that
  auto-merges once a maintainer approves its held runs, when a product
  releases. `scripts/checks/no-typed-version.sh` fails the build
  on a version outside a marker, in the page and the diagram.
- **A planned product is a dashed card, and says only what it is for.** It
  names the product, the job and the intended standards, links its repository
  and its `LICENSE`, shows the domain as text until it serves a page, and
  carries one `data-repo` badge that renders "code moved <day>" from the
  repository's last push ("no repository yet" from a 404). Its mark and hue are
  copied from its repository like any other product's. It has no row in the
  status table. When it publishes a first release, the refresh pull request
  renders the tag; that is the signal to move the card into the released grid,
  link its site, and add it to the status table.
- **Say what is true about a product, and let its own site carry the detail.**
  A specification version, a database version, a FHIR release name, a code
  system list or a crate list moves with a product release and belongs on that
  product's site. The page names the standard and links the pin.
- **The parent owns no hue.** FerroFORMS is rose, FerroEHR is rust, FerroTERM
  is teal, FerroBRIDGE is indigo; FerroPIX, FerroFED, FerroTASK and
  FerroSMART are plum, azure, emerald and yellow. The shared libraries, FerroSYS included, own no hue. FerroHEALTH is
  iron and steel, and spends a product hue only where that product is named. Every product's values in
  `assets/brand/tokens.css` are copied verbatim from its own `tokens.css`; a
  new hue is chosen with `scripts/brand/hue-distance.py` before it goes there.
  The mark stays at four strokes: they are the data path (FerroFORMS, FerroEHR,
  FerroTERM, FerroBRIDGE), and FerroPIX, FerroFED and FerroTASK frame it,
  released or not.
- **FerroSMART is the one authorisation server.** It issues the SMART
  access tokens and holds their signing keys, behind the deployment's own
  sign-in (owner, 2026-11-16 and 2026-11-17). Every other product is its own
  SMART App Launch 2.x resource server, through FerroSMART's
  `ferrohealth-smart` in its own process, against FerroSMART or any other
  authorization server the deployment names, and `ferrohealth-authz` makes
  the policy decision there too. No other product and no library is drawn
  or described as one.
- **The brand artwork is all rights reserved.** The SVG, PNG and ICO files in
  `assets/brand/` and `assets/diagrams/` are under `TRADEMARKS.md`, and every
  SVG there carries `LicenseRef-FerroHEALTH-Brand`, a new one included. The
  site, the scripts, the docs and `tokens.css` stay Apache-2.0.
- **A licence link points at the product's own `LICENSE`.** The BUSL-1.1
  boilerplate fills none of its parameters in, so a reader who follows it sees
  a blank Additional Use Grant. The page links each repository's `LICENSE` and
  states the terms beside the link. `scripts/checks/licence-links.sh` holds it.
- **A diagram is a file, never inline artwork.** It lives in
  `assets/diagrams/` with its palette written in as literal values and a
  `prefers-color-scheme` query inside the file, so one copy serves the page,
  a README, and a slide. The architecture diagram is drawn by
  `scripts/diagrams/ferrohealth-architecture.py`: edit the declarations there,
  regenerate the SVG and its raster, and never edit the SVG by hand.
  `scripts/checks/diagram-generated.sh` fails the build when they differ.
- **A product's mark is copied, and never edited here.** When a product changes
  its mark, refresh the copy from its source. When the copy would have to differ
  from upstream, fix it upstream instead and file the issue there.
- **Every `uses:` in a workflow is pinned to a full commit SHA** with a trailing
  version comment, `permissions: {}` at workflow level, and no `${{ }}` inside
  `run:`.
- **Comments follow `.claude/rules/comments.md`:** a comment says why, the
  budgets are 8 lines, and pending work is `TODO(#N)` with its issue.
- **Prose follows `writing-style.md`:** no em dashes, no "not X but Y", no
  decorative triads, no filler buzzwords.
- **Branches use conventional types** (`feat/`, `fix/`, `chore/`, `docs/`,
  `refactor/`, `perf/`, `test/`, `ci/`).
- **NEVER add AI or Claude attribution** to commits, PRs, issues, or code: no
  `Co-Authored-By`, no "Generated with", ever. The `no_attribution_guard.sh`
  PreToolUse hook blocks the command before it runs.
- **Never weaken a check to go green.** Fix the cause.

## Issue workflow (the loop)

The tracker is GitHub Issues and the open list is the worklist
(`.claude/rules/issue-workflow.md`). The type (Bug, Feature, Task), the
priority (Urgent, High, Medium, Low) and the effort (High, Medium, Low) are
GitHub's native issue type and the organisation's `Priority` and `Effort`
issue fields, never labels, set with `scripts/gh/fields.sh`; an issue is filed
with `scripts/gh/fields.sh new` so it carries all three from the start. A Task
carries exactly one work-kind label (documentation/chore/refactor/perf/test/
ci), and an area label is added as needed (`site`, `brand`, `build`). Read an
issue with `gh issue view <n> --json title,body,comments`, never `--comments`,
which prints nothing for an issue without comments. A PR declares `Closes #N`.
Work that belongs in a product repository is
filed there, with the evidence from here. The SessionStart hook prints the
open list with `<Type/Priority>` after each title.

## Working discipline (`.claude/`)

Path-scoped rules load when files in their scope are read; the rest apply
always.

- `.claude/rules/writing-style.md`: no AI tells in any prose. The top priority.
- `.claude/rules/site.md`: the page's hard rules, the family book's place,
  rules and contents, the brand rules that reach both, and what belongs on a
  product's own site instead.
- `.claude/rules/comments.md`: comment budgets for HTML, CSS, SVG, and shell.
- `.claude/rules/ci-cd.md`: workflow security, the CI lanes, and how the site
  publishes.
- `.claude/rules/issue-workflow.md`: the tracker loop, the type, priority and
  effort fields, the labels, and branches.
- `.claude/rules/ai-code-review.md`: SonarQube Cloud as an advisory second
  opinion, how this repository is analysed, and how a finding is dismissed.
- `.claude/memory/`: the owner's standing decisions, indexed in
  `MEMORY.md`. `family-architecture.md` is a verbatim copy of the family
  architecture every product repository carries; the page, the book and the
  diagram describe the family as it does.

## References

- @assets/brand/README.md: the brand authority (the mark, the palette, the
  usage rules, the raster pipeline).
- @README.md: what the repository is, how to build it, and how it deploys.
- `website/landing/assets/products/README.md`: where each product mark came
  from.
- The product sites carry the detail this page links to:
  <https://ferroforms.eu>, <https://ferroehr.eu>, <https://ferroterm.eu>,
  <https://ferrobridge.eu>, <https://ferrofed.eu>, <https://ferropix.eu>.
