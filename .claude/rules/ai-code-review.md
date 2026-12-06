<!-- SPDX-FileCopyrightText: Cadasto B.V. -->
<!-- SPDX-License-Identifier: Apache-2.0 -->

# Machine review (SonarQube Cloud): advisory, never authority

SonarQube Cloud analyzes every pull request and every push to `main` (project
`FerroHEALTH_FerroHEALTH`, organization `ferrohealth`, the built-in "Sonar
way" quality gate). It is a second opinion beside the local gates, and it
reads what this repository holds: shell, Python, HTML, CSS, XML and YAML,
the workflows included.

This repository uses SonarQube Cloud's Automatic Analysis, which the
SonarQube Cloud GitHub App runs. It has no Sonar workflow and no
`sonar-project.properties`. The analysis scope and exclusions are the
project's settings in SonarQube Cloud, and no coverage report is imported,
because the repository has no test suite that writes one. A product
repository runs CI-based analysis from a workflow instead, because it imports
a coverage report; the two cannot both run on one project.

It is a **second opinion**. It is not authority, and it gates no merge.

## Precedence: a finding never outranks the sources

1. The specifications the family lane and the demo exercise (HL7 FHIR, IHE,
   openEHR ITS-REST, SMART App Launch), and the laws the family book cites:
   the oracle.
2. The hard rules: `CLAUDE.md` and the `.claude/rules/*.md` files.
3. The local gates: `shellcheck --severity=style`, `actionlint`, `zizmor`,
   and the guards under `scripts/checks/` that `ci-cd.md` lists.
4. The analyzer.

A finding that contradicts a specification, or asks for something the rules
forbid, is wrong by construction. Nothing it reports loosens a gate: never
weaken a check, a lane or a test because a finding suggested it.

## Rules

- **It gates no merge.** The quality gate is informational; merges are
  decided by the CI lanes and review.
- **Findings are acted on by hand, in a normal change**, never applied through
  a UI that would attribute a commit to a bot. The no-AI-attribution rule has
  no exceptions.
- **A wrong finding is data, not a silent suppression.** Dismiss it in
  SonarQube Cloud as False positive or Accepted with a one-line reason, and
  record the rule and the reason on one tracker issue per rule group, filed
  with `scripts/gh/fields.sh new`. Change the project's analysis scope only
  when the scope is wrong, never to make a number go down.

## Official documentation (durable citations)

- <https://docs.sonarsource.com/sonarqube-cloud/>
- <https://docs.sonarsource.com/sonarqube-cloud/advanced-setup/automatic-analysis>
