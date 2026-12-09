<!-- SPDX-FileCopyrightText: Cadasto B.V. -->
<!-- SPDX-License-Identifier: Apache-2.0 -->

# Memory index

- [Family architecture](family-architecture.md): owner 2026-10-25, six
  servers (FerroEHR, FerroBRIDGE, FerroFED, FerroPIX, FerroTERM, and
  FerroSMART, the SMART authorization server, owner 2026-11-17) that reach
  each other only over published protocols; shared crates
  (FerroAUDIT, FerroUI, FerroSYS) for cross-cutting work, and FerroSYS is never
  a control plane; no product embeds another's
  domain; every console is server-rendered. A verbatim copy of the page every
  family repository carries.

## Family rules (carried in every FerroHEALTH repository, 2026-11-09)

- [No compatibility shims](no-compat-shims.md): refactors break APIs freely and leave no deprecated item, alias, re-export or stub; a removal refusal lives ONE release, then is deleted fully; no legacy support ever; owner 2026-11-01, 2026-11-09
- [No half solutions](no-half-solutions.md): build what the issue asks the proper way and validate the need against its consumer first; a breaking change moves the minor version, never shape a design to dodge semver; owner 2026-11-08
- [EHDS above openEHR](ehds-above-openehr.md): where Regulation (EU) 2025/327 conflicts with a standard's text the Regulation wins; never revert EHDS behaviour to pass a conformance row; owner 2026-11-09
- [Terminology via the server](terminology-via-server.md): every production value map goes through a FHIR terminology server over ferrobridge-term; embedded or offline maps are test-only; owner 2026-11-09
- [Workers on Opus only](workers-on-opus-only.md): every subagent is model opus; never Fable, Sonnet or Haiku as a worker; owner 2026-10-30
- [Ten worker slots](worker-cap-ten.md): up to 10 implementation workers at once across the family since 2026-11-03, replacing the cap of 5
- [No workflows for workers](no-workflows-for-workers.md): start workers with the Agent tool only, since a workflow agent cannot be messaged; owner 2026-11-01
- [Worker scratch subfolders](worker-scratch-subfolders.md): scratch files under the worker's own scratchpad subfolder, never the root; check a file is yours before --body-file and re-read the PR body; 2026-10-20
- [Worker wait loops](worker-wait-loops.md): no self-matching pgrep waits, one wait per output, push a finished branch, stop a process by PID and never pkill; 2026-10-16
- [Podman load lock](podman-load-lock.md): workers take turns on the shared podman machine through one noclobber lock file, one sweep at a time, and tear down before release; 2026-11-16
- [Quiet host for perf runs](quiet-host-perf-runs.md): a baseline capacity run of FerroEHR runs with every worker stopped and Podman empty, and perf fixes come only after it; owner 2026-11-17
- [Workers never idle on the merge queue](workers-never-idle-on-merge-queue.md): start the next independent issue in a fresh worktree while a PR waits in the queue; owner 2026-11-03
- [Workers own every open PR](workers-own-every-open-pr.md): drive every PR you opened to merge; the orchestrator sweeps every open PR after each merge, red main first; owner 2026-11-01, 2026-11-03
- [PR backlog discipline](pr-backlog-discipline.md): several open PRs are fine if each merges cleanly; disjoint files, no stacked PRs, every PR tracked to its merge; owner 2026-10-17
- [Worktrees in the repo](worktrees-in-repo.md): every worktree at <repo>/.claude/worktrees/<name>, never a sibling folder or the scratchpad; owner 2026-10-21
- [Remove worktrees after merge](remove-worktrees-after-merge.md): remove each worktree, its branches and its target/ once its PR merges and its worker has handed back; owner 2026-10-15, 2026-10-19
- [Admin bypass stays](admin-bypass-stays.md): the org-admin bypass on main stays in every family repo; nobody merges through it; owner 2026-10-21
- [Decide, do not ask](decide-dont-ask.md): make tracker, design and release calls yourself and act; ask the owner only when a tool is refused; owner 2026-11-03
- [Autonomous loop](autonomous-loop.md): never stop and never wait idle; keep working the issues while PRs drain; owner 2026-10-17
- [Always a next milestone](next-milestone-always.md): every repo keeps a milestone with a due date after the active one; owner 2026-11-03
- [One milestone at a time](one-milestone-at-a-time.md): every worker on the current milestone until it is cut; en-route issues join it and are fixed first; owner 2026-10-19
- [Shared-crate blockers](shared-crate-blockers.md): every filed issue gets a milestone; a shared-crate defect goes in the owner repo's current milestone with a worker at once; no consumer workaround; owner 2026-11-07
- [Release cuts run from the session](release-tag-and-approve-autonomously.md): merge the release PR, sign and push the tag and approve the crates-io gate yourself; owner 2026-09-13 to 2026-11-03
- [Memory lives in the repo](memory-lives-in-repo.md): every learning is a tracked file here, never a per-user note; owner 2026-09-04
- [Signed commits and the merge queue](merge-queue-signed.md): main takes only signed commits through the merge queue; no commit-message line starts with "-" or a git header word; 2026-11-09
- [PR auto-merge](pr-auto-merge.md): arm gh pr merge <n> --auto --squash as its own command the moment a PR opens (no merge queue here); never --admin; owner 2026-09-04
- [Subagent reports go to a file](subagent-reports-to-file.md): a long agent report is written to the agent's scratch subfolder and read from there; 2026-09-12
- [Sibling projects](sibling-projects.md): the other family repositories are read-only prior art from here; a change there is made in its own checkout and PR
- [Fix-first cadence](fix-first-cadence.md): an issue filed while working a unit is fixed before the next unit starts; never weaken a test
- [Lean comments, no history](lean-comments-no-history.md): comments rare and short, describing only the current code; a changed comment is rewritten whole, never extended with the old way; owner hard rule 2026-11-23
- [Family memories in every repo](family-memories-every-repo.md): a family-wide owner rule goes into every FerroHEALTH repo's `.claude/memory` through a merged PR; owner 2026-11-23
- [Every measure a badge](every-measure-a-badge.md): every conformance measurement shows as a generated README badge held by CI, short label and count, minimal text around the badges; owner 2026-11-27
- [Badge icons](badge-icons.md): every README badge shows an icon and a label from the family vocabulary (githubactions, github, the scale and shield-check pictograms, rust, docsdotrs, docker, mdbook, sonarqubecloud, europeanunion, openid, the badge-logos pictograms for specifications), held by `badge_logo_readme` in CI; owner 2026-12-09
- [Act on the named scope](act-on-the-named-scope.md): a bulk action on
  issues, PRs or repos covers only the repository or set the owner named; it
  is never widened to the whole family on the orchestrator's own reading
  (owner 2026-11-23)
- [Active milestone only](active-milestone-only.md): every workable issue goes
  into the release being worked on now; the far milestones (v0.1.0, v1.0.0)
  only hold work blocked on another release or upstream (owner 2026-11-24,
  every family repo)
- [Benchmark before stable](benchmark-before-stable.md): Benchmarks never
  block a release candidate, but every product measures performance against
  its previous release before a stable release; FerroHEALTH ships
  enterprise-grade, not slow, software
- [Challenge every conformance gap](challenge-every-conformance-gap.md): Every
  conformance badge, self-assessment or pass list below 100% is challenged,
  including rows marked not-applicable, upstream or partly met; none is
  accepted without spec evidence
- [FerroHEALTH not in production](ferrohealth-not-in-production.md): No
  FerroHEALTH product is in production (owner, 2026-11-19), so design fixes
  are done as full refactors and rewrites, correct from the start, with no
  compatibility layer
- [FerroSMART v1 not yet](ferrosmart-v1-not-yet.md): Do not start work on
  FerroSMART's ferrosmart-v1.0.0 milestone until the owner says so
- [FerroUI in scope for components](ferroui-in-scope-for-components.md):
  Workers may change FerroUI to add or improve components a product needs;
  FerroUI is no longer excluded for that
- [File upstream reports](file-upstream-reports.md): upstream reports are
  filed on the upstream's own tracker, after an independent check against the
  current spec text (owner 2026-12-08)
- [Never delete tags](never-delete-tags.md): A pushed release tag is never
  deleted or moved; a wrong tag is superseded by the next patch version
- [No openEHR SM citations](no-openehr-sm-citations.md): the openEHR SM
  (Service Model) is never cited as an authority in any family repo, because
  SM is being deprecated (owner 2026-12-01)
- [No parking behind cascades](no-parking-behind-cascades.md): Never park
  finished work because it forces a family version cascade (a fhir-types
  minor, ihe-* bumps); run the cascade at once across the repos
- [No stacked PRs on a squash queue](no-stacked-prs-squash-queue.md): The
  FerroHEALTH merge queues squash, so stacked PRs conflict once the lower one
  lands; land one PR at a time, or let the top PR carry the stack and close
  every issue it delivers
- [No unencrypted DB traffic](no-unencrypted-db-traffic.md): No shipped
  config, compose file, probe or hosted box in the family connects to
  PostgreSQL without verified TLS; unverified_transport is an operator escape
  hatch only
- [Official specs lead](official-specs-lead.md): the EU texts and the official
  HL7, IETF and OpenID specifications lead every design; a product's own
  architecture document only records what was built and never decides (owner
  2026-11-23, every family repo)
- [Re-check blocked issues](recheck-blocked-issues.md): Blocked and
  upstream-report issues are re-checked against upstream on a cadence; the
  open list never only grows
- [Releases before v0.1.0](releases-before-v0-1-0.md): Products heading to
  v0.1.0 keep cutting v0.0.x releases for work that must ship before it;
  v0.1.0 holds the stable release with full docs
