---
paths: [".github/**", "scripts/**"]
---

# CI/CD and supply-chain discipline

No spec governs this: our own design, and the same posture the four product
repositories hold, scaled to a static site. Grounded in the OWASP GitHub Actions
Security Cheat Sheet, SLSA v1.0, and OpenSSF Scorecard.

## Workflow security (every workflow, no exceptions)

- **Every `uses:` is pinned to a full commit SHA** with a trailing `# vX.Y.Z`
  comment. A tag or branch ref is a finding.
- **`permissions: {}` at workflow level**, with the minimum granted per job.
  The deploy job is the only one that holds `pages: write` and `id-token: write`.
- **`persist-credentials: false`** on every `actions/checkout`.
- **No `${{ }}` interpolation inside `run:`.** Pass context through `env:`, which
  is what keeps a template injection out of the shell.
- **Only main deploys.** `build` runs on every event; `deploy` is gated on
  `github.event_name != 'pull_request' && github.ref == 'refs/heads/main'`, so
  neither a pull request nor a dispatched build on a branch publishes.

## Lanes

`ci.yml` runs on every push and pull request:

- `workflows`: `actionlint` and `zizmor --min-severity=low` over
  `.github/workflows/`.
- `shell`: `shellcheck --severity=style` over every tracked shell script.
- `prose`: `scripts/checks/writing-style.sh`, the mechanical half of
  `writing-style.md`.
- `versions`: `scripts/checks/no-typed-version.sh`, no version a product moves
  outside a rendered marker.
- `diagram`: `scripts/checks/diagram-generated.sh`, the committed architecture
  SVG is what `scripts/diagrams/ferrohealth-architecture.py` draws.
- `book revisions`: `scripts/checks/book-revisions.sh`, every page of the
  family book is dated and `revisions.md` agrees.
- `db transport`: `scripts/checks/db-transport.sh`, every PostgreSQL
  connection a committed file makes to a host that is not loopback says
  `sslmode=verify-full`, and none sets `unverified_transport = true`.
- `family lane scope` and `family`: whether the change reaches the family
  end-to-end lane, and the lane itself, called from `family-e2e.yml` when it
  does.

`pages.yml` installs the documentation toolchain pinned in
`scripts/site/toolchain.sh` (through the SHA-pinned `taiki-e/install-action`),
lints the book with `mdbook-lint`, assembles the site with the book, runs
`scripts/checks/internal-links.sh`, `scripts/checks/csp.sh` and
`lychee --offline --include-fragments` over the result, and deploys from
`main`. External links are not fetched for a pull request: a remote outage
says nothing about the change. `links.yml` opens the links to the family's own
sites and repositories once a week and names the dead ones in one issue.

`refresh.yml` runs every six hours. It reads the committed figures in
`website/site/figures.json` again with `ferrohealth-site figures`, moves the image
pins of the family lane and the demo with `scripts/e2e/pin-images.sh`, has
every product image check the configuration the lane and the demo give it
(`scripts/e2e/config-check.sh`, through `e2e/family/run.sh --config-only` and
`demo/up.sh --config-only`) and names a refusal in the pull request, and, when
a file changed, resets `chore/refresh-release-fallbacks` to the main commit it
rendered against and commits there through the GraphQL `createCommitOnBranch`
mutation, opens or updates one pull request, dispatches `ci.yml` and
`pages.yml` onto that branch, and enables auto-merge. The pull request's own
`pull_request` runs of CI and Pages start at `action_required`, because the
repository's Actions approval policy counts their actor, `github-actions[bot]`,
as a first-time contributor. Those held runs are the pull request's checks, and
the dispatched runs do not count for it, so the pull request merges only after
a maintainer approves the held runs and they pass; the dispatched runs give the
verdict on the commit beforehand. GitHub signs both the API commit and
the squash merge, which satisfies the ruleset's signature rule; a `git commit`
pushed from the runner is unsigned and leaves the pull request blocked. Nothing in it
needs a secret beyond the workflow token.

`family-e2e.yml` runs the family end-to-end lane weekly and on dispatch, and
`ci.yml` calls it as a reusable workflow, so `conclusion` waits on it, for a
pull request or a merge group that touches `e2e/family/`, `scripts/e2e/` or
the workflow, and for every dispatched CI run. A change that touches none of
them skips the lane, and `conclusion` passes. The ruleset therefore requires
no check of its own for the lane. A failed run outside a pull request or a
merge group (the schedule, a dispatch, the Refresh workflow's runs on its
branch) opens the
issue `The family end-to-end lane is failing` through
`scripts/gh/fields.sh new`, or comments on it while it is open, so a red lane
is never silent.

`pin-freshness.yml` runs `scripts/e2e/pin-images.sh --check` every Monday and
opens one issue per product image pin behind its product's latest release or
image index digest, titled `Pin behind the product's latest release: <image>`,
naming the pin, the release and the release notes to read; it rewrites that
issue's body while it stays open. A pin behind on `main` means the Refresh
pull request did not merge, or the pin is the demo's, which moves by hand. A
pull request that changes the lane runs it as a dry run that files nothing.

## The published site

- The custom domain is configured in the repository's Pages settings.
  `website/site/public/CNAME` travels with the artifact so the domain survives a
  switch back to branch-based publishing.
- The six-hourly schedule exists because the page carries each product's
  latest release and last push. A release cut in any product or shared
  library reaches the page without a commit here, and `refresh.yml` then moves
  the committed fallbacks to match.
- **Never add AI or Claude attribution** to a commit, a PR, or release text.

## Never

- Never unpin a `uses:` to a tag or a branch, widen a job's permissions without
  cause, or interpolate context into `run:`.
- Never weaken a gate to go green. Fix the cause.
