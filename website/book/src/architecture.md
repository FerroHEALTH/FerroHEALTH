# How the products fit together

Revised 2026-12-24.

The FerroHEALTH family is seven products, each its own server, image and
repository, and each reaches the others only over a published protocol. No
product is a compile-time dependency of another. This page says who owns
what, which protocol each speaks, which shared libraries they are built from,
and what running them side by side involves. Each product's own book carries
its configuration and its pinned specification versions.

| Product | What it is | How the others reach it |
|---|---|---|
| FerroEHR | the openEHR Clinical Data Repository | openEHR ITS-REST and AQL |
| FerroBRIDGE | openEHR to HL7 FHIR (FHIRconnect) and to the OMOP Common Data Model (OMOCL), and clinical HL7 Version 2 messages mapped in through HL7's Version 2 to FHIR guide | it calls the CDR over ITS-REST; clients call its FHIR face and its MLLP listener |
| FerroFED | the federation gateway (the openEHR Federation Tier with AQL, EHDS cross-border exchange, MyHealth@EU) | it calls each CDR over ITS-REST; clients call its ITS-REST and FHIR faces |
| FerroPIX | the Master Patient Index (IHE PIX, PIXm, PDQ, PDQm, PMIR) | IHE PIXm, PDQm and PMIR, and the HL7 Version 2 identity feed and queries (ITI-8, ITI-9, ITI-21) over MLLP |
| FerroTERM | the HL7 FHIR terminology server | the FHIR terminology operations |
| FerroSMART | the SMART App Launch 2.x authorization server | SMART App Launch 2.x, OAuth 2.0 and OpenID Connect; every product checks its tokens through FerroSMART's `ferrohealth-smart` |
| FerroTASK | task planning and decision support: work plans to FerroHEALTH's Task Planning draft and decision modules to its CDS draft | CDS Hooks and its REST API on the openEHR ITS-REST binding; it calls the CDR over ITS-REST and AQL |

## Each product in its own lane

A product does one job and leaves the others' jobs to them:

- **FerroEHR implements no FHIR, OMOP, federation or IHE profile.** FHIR and
  OMOP are FerroBRIDGE's, federation is FerroFED's, and identity and the IHE
  profiles are FerroPIX's.
- **A product that needs another's function calls that server as a client**,
  over the other's protocol. FerroEHR validates codes at FerroTERM over the
  FHIR terminology API, and FerroFED asks FerroPIX who a patient is; neither
  carries a terminology or an identity service of its own.
- **Nothing is written twice.** What every product needs lives in a shared
  library, and the protocol clients and models live with the product that
  owns the protocol. When one lacks something, it is added in the repository
  that owns it and released, and no product keeps a local copy.
- **Every console is drawn from FerroUI.** Each page is drawn by the console's
  server from FerroUI's React components, so it shows before its scripts load.

FerroFORMS, an openEHR form builder and renderer at
<https://ferroforms.eu/>, is paused. It is still drawn and listed, as a client
of the CDR and of the terminology server.

[![What calls what across the FerroHEALTH family](../assets/diagrams/ferrohealth-architecture.svg)](../assets/diagrams/ferrohealth-architecture.svg)

The diagram is one file, shared with the family site and drawn by a generator
in the FerroHEALTH repository. Select it to open it at full size.

## Reading the diagram

The frame is one FerroHEALTH instance serving one organisation. The eight
inside are the products, the paused one included; clinicians, applications, HL7 FHIR, HL7 Version 2
senders, the OMOP database and other organisations sit outside it. FerroFORMS
is greyed out because it is paused. The band under the frame holds
the shared libraries, which run inside the products and take no call.

Left to right is the order data moves. The top row is the data path:
FerroFORMS takes the record down, FerroEHR keeps it, FerroTERM gives its codes
meaning, and FerroBRIDGE carries it out and brings HL7 Version 2 messages in.
FerroPIX, FerroFED and FerroTASK frame that path. An arrowhead
points at what is called or written to, and each edge names the
specification it speaks.

## Which product calls which

| Caller | Calls | Over | What for |
|---|---|---|---|
| FerroFORMS (paused) | FerroTERM | the FHIR terminology API, `$expand` | the codes a coded field admits |
| FerroFORMS (paused) | FerroEHR | the openEHR REST API | committing the compositions a form produces |
| Any application | FerroEHR | the openEHR REST API and AQL | reading and writing the record directly |
| FerroEHR | FerroTERM | the FHIR terminology API, `$validate-code` | validating a coded value at commit time, as a client |
| FerroBRIDGE | FerroEHR | the openEHR REST API | reading the record it carries out, and committing what it maps in |
| FerroBRIDGE | FerroTERM | the FHIR terminology API, `$lookup` and `$translate` | resolving a display and translating a code |
| HL7 FHIR clients | FerroBRIDGE | its FHIR face, both ways | reading openEHR out as FHIR, and writing FHIR back in |
| HL7 Version 2 senders | FerroBRIDGE | its MLLP listener | clinical HL7 Version 2 messages, mapped through HL7's Version 2 to FHIR guide and committed to the CDR |
| FerroBRIDGE | an OMOP Common Data Model database | SQL | a batch load of typed rows, for research |
| Applications | FerroFED | its ITS-REST and FHIR faces | one query answered from every node of a federation |
| FerroFED | FerroPIX | IHE PIXm | who the patient is and where the records are, before it dispatches a query |
| FerroFED | FerroEHR and other organisations' openEHR CDRs | the openEHR REST API and AQL | each node's part of the answer, merged with the node named |
| An EPD | FerroTASK | CDS Hooks | decision-time cards from a decision module, and the feedback on them |
| Applications | FerroTASK | its REST API on the openEHR ITS-REST binding | deploying work plans and decision modules, running them, and the worklist of tasks |
| FerroTASK | FerroEHR | the openEHR REST API and AQL | reading what a work plan or a decision module needs, and committing each result as a contribution |
| FerroTASK | FerroTERM | the FHIR terminology API, `$validate-code` and `$subsumes` | the terminology functions inside a decision module |
| FerroFED | FerroTERM | the FHIR terminology API | the codes in the European documents it writes |
| FerroPIX | FerroTERM | the FHIR terminology API | the table values of an HL7 Version 2 message |
| FerroFED | FerroBRIDGE | its FHIR face | documents a member serves as FHIR |
| Other organisations | FerroFED | its FHIR face | the documents a national contact point or another community asks for |
| FerroEHR | FerroPIX | IHE PIXm | the subject of an EHR, as the pseudonym FerroPIX mints |
| FerroBRIDGE | FerroPIX | IHE PIXm, and the ITI-104 feed | which patient a message or a resource is about, and the patients it brings in |
| FerroSMART | FerroPIX | IHE PIXm or PDQm | the patient who signs in with an identity wallet |
| HL7 Version 2 systems | FerroPIX | its MLLP listener | the identity feed and the identity queries |
| FerroPIX | FerroEHR, FerroBRIDGE and FerroFED | IHE PMIR | each change of an identity they subscribed to |
| FerroSMART | FerroEHR | the openEHR REST API | the EHR of the patient an app is launched for |
| FerroSMART | a FHIR server | HL7 FHIR | the list a person chooses the patient from |

Three products need more than a row:

- **FerroPIX** is the Master Patient Index, and identity and the IHE identity
  profiles are its job alone. It answers IHE PIXm, PDQm and PMIR, and the
  HL7 Version 2 identity feed and queries (ITI-8, ITI-9, ITI-21) over MLLP.
  FerroFED asks it where a patient's records are (PIXm) before it dispatches a query, and
  keeps no identity service of its own. FerroEHR looks the subject of an
  EHR up there as a client (PIXm), so the subject an EHR_STATUS
  carries can be the pseudonym FerroPIX mints. FerroPIX publishes the crates
  of the identity specifications, `ihe-iti` and `nl-generic-functions`, the
  Dutch Generic Functions, for every product to use.
- **FerroTASK** is the task planning and decision support server. It runs
  work plans written to FerroHEALTH's Task Planning draft and evaluates
  decision modules written to FerroHEALTH's CDS draft, both of which read the
  patient's data by archetype and template path. It works against any openEHR
  CDR and keeps no clinical record of its own: its store holds the
  definitions, the running plans and the history of what it did. An EPD
  reaches its decision service over HL7 CDS Hooks. Its operator console, on
  FerroUI, has two areas: the operations area, where an operator reads the
  running plans, the deployments and the audit of operator actions with no
  patient data on any page, is built; the definitions area, where an author
  writes and validates work plans and decision modules, is planned. The
  drafts and the pins of every standard it speaks are in
  [its repository](https://github.com/FerroHEALTH/FerroTASK/blob/main/docs/VERSIONS.md).
  The family diagram leaves its terminology call out, because that line
  would cross two others.
- **FerroSMART** is the SMART App Launch 2.x authorization server. It issues access tokens with the launch context, behind the sign-in
  system the deployment already runs, which serves login only. Every product
  checks the tokens it is handed through FerroSMART's `ferrohealth-smart`
  crate, against FerroSMART or any other authorization server the deployment
  names, so the table has no row for it.

Every call in the table speaks a published specification, so any product can
be swapped for another implementation of the same standard: FerroTERM for any
FHIR terminology server, FerroEHR for any openEHR CDR, and so on.

## The shared libraries

What every product would otherwise write for itself lives in three shared
libraries. FerroAUDIT and FerroSYS are Rust crates on crates.io, and FerroUI is
an npm package. Each is released from its own repository under the Business
Source License 1.1 and built into the products that use it. A shared library carries cross-cutting work and never a
product's domain. None of them is a product: none runs as a process, and
nothing calls one over the network, so the diagram draws them as a band
outside the instance with no edges.

| Library | Packages | What it does | Who uses it |
|---|---|---|---|
| [FerroAUDIT](https://github.com/FerroHEALTH/FerroAUDIT) | `ihe-atna`, `ehds-logging` | The whole audit trail: the IHE ATNA Record Audit Event (ITI-20) and the Basic Audit Log Patterns (BALP), with sending, the store-and-forward spool ITI-20 asks of a sender, forwarding and retrieving; and the record of each access to electronic health data that Regulation (EU) 2025/327 asks of an EHR system | FerroEHR, FerroBRIDGE, FerroFED, FerroPIX, FerroSMART and FerroTASK |
| [FerroUI](https://github.com/FerroHEALTH/FerroUI) | `@ferrohealth/ui`, `@ferrohealth/site` | The one source for the user interface of every operator console: the components, the stylesheet with a theme per product, and the design, as [its rendering model](https://github.com/FerroHEALTH/FerroUI/blob/main/docs/rendering-model.md) describes. It also holds what the family's public sites are built with | FerroEHR, FerroTERM, FerroBRIDGE, FerroFED, FerroPIX, FerroSMART and FerroTASK |
| [FerroSYS](https://github.com/FerroHEALTH/FerroSYS) | `ferrohealth-*` crates, listed in its README | The system plumbing every product shares: secrets and redaction, configuration, logging and OpenTelemetry, health, the HTTP stack and its drain, the usage report, the performance gate and post-quantum OpenPGP signatures. It is a set of crates like FerroAUDIT, never a control plane or a central service. Every crate is published on crates.io on its own release line, and [the FerroSYS releases](https://github.com/FerroHEALTH/FerroSYS/releases) name the current version of each. | FerroEHR, FerroTERM, FerroBRIDGE, FerroFED, FerroPIX, FerroSMART and FerroTASK |

The protocol clients and models stay with the product that owns the
protocol, and every other product uses them from there:

| Crates | Published by | What they are |
|---|---|---|
| `fhir-types`, `ferrobridge-term` | FerroBRIDGE | the generated HL7 FHIR model, and the FHIR terminology client |
| `ihe-iti`, `nl-generic-functions` | FerroPIX | the IHE identity profiles, and the Dutch Generic Functions |
| the `openehr-*` crates | FerroEHR | the openEHR models and the ITS-REST client |
| `ferrohealth-smart`, `ferrohealth-authz`, `ferrohealth-session` | FerroSMART | the SMART App Launch and OAuth 2.0 resource server every product checks its callers with, the policy decision, and the operator consoles' sign-in |

The release of FerroAUDIT and of FerroUI is on the
[family site](https://ferrohealth.eu/libraries/), read from its repository.

## Running them side by side

No product needs another to start. A deployment runs the ones it needs, each
as its own process or container, and points each caller at the others through
its configuration:

| Product | Where its book describes deploying it |
|---|---|
| FerroFORMS (paused) | [The renderer](https://ferroforms.eu/docs/operate/renderer.html) |
| FerroEHR | [Installation](https://ferroehr.eu/docs/latest/installation/index.html) |
| FerroTERM | [Installing](https://ferroterm.eu/docs/operate/install.html) |
| FerroBRIDGE | [What FerroBRIDGE runs beside](https://ferrobridge.eu/docs/operate/deployment-shape.html) |
| FerroFED | [The container](https://ferrofed.eu/docs/operate/container.html) |
| FerroTASK | [Deploying FerroTASK](https://github.com/FerroHEALTH/FerroTASK/blob/main/docs/deployment.md) |

Five rules hold across the family:

- **One instance per organisation.** FerroEHR is single-tenant: several
  organisations are served by several instances, each with its own database.
  The diagram's frame is one such instance.
- **The record lives in the CDR.** FerroEHR holds the record. FerroBRIDGE's
  FHIR face stores nothing, and its OMOP load writes into a database outside
  it. FerroFED holds no clinical data of its own: it passes each node's answer
  through. FerroTASK reads the record from the CDR and commits each result
  back to it, and its own store holds no clinical record.
- **The products meet over published specifications.** Every edge in the
  diagram is one. FerroEHR and FerroBRIDGE meet only over the openEHR REST
  API, which is what lets them form one EHR system under the EHDS while
  staying independent of each other
  ([intended purpose](ehds/intended-purpose.md)).
- **Each product authorises its own callers.** Every product is its own
  SMART App Launch 2.x resource server: it checks the access tokens it is
  handed through FerroSMART's `ferrohealth-smart` in its own process, against
  FerroSMART or any other authorization server the deployment names.
  FerroSMART issues the tokens and holds their signing keys; no other
  product, and no library, does.
- **Audit is written once.** FerroAUDIT is the family's audit
  implementation, sending to an Audit Record Repository the deployment runs.
  FerroEHR, FerroBRIDGE, FerroFED, FerroPIX, FerroSMART and FerroTASK write
  their audit trails through it, and all of them but FerroPIX their EHDS access records.
  FerroBRIDGE keeps one for each access to its FHIR facade, because the openEHR REST API carries no end-user identity and
  FerroEHR's record of that access names only the bridge.

## The family end-to-end lane

Each product tests itself, and some test against one sibling. The
[family end-to-end lane](https://github.com/FerroHEALTH/FerroHEALTH/tree/main/e2e/family)
runs the products together: it starts the published container image of each
one, side by side, and drives one synthetic patient through all of them. No
specification governs a test across products, so the lane is the family's own
design. It runs
[on GitHub Actions](https://github.com/FerroHEALTH/FerroHEALTH/actions/workflows/family-e2e.yml)
every week, on demand, and on every pull request that changes it.

What it checks, step by step:

| Step | Product | What the lane asserts |
|---|---|---|
| 1 | FerroTERM | It serves the synthetic code systems, value set and concept map mounted into it: a display by `$lookup`, a member by `$validate-code`, a translation by `$translate`. |
| 2 | FerroEHR, two nodes | Each node takes the synthetic templates, an EHR for the patient under its own `ehr_id`, and a composition. |
| 3 | FerroBRIDGE and FerroTERM | A `Condition` written through FerroBRIDGE's FHIR facade with a coding that carries no display reads back with the display FerroTERM's `$lookup` gave as its text, and node A stores the code with that display. |
| 4 | FerroEHR | Node A holds two compositions for the patient and node B one. |
| 5 | FerroPIX | Both sites feed the patient (ITI-104), the cross-reference names both nodes' `ehr_id`s (PIXm, ITI-83), and a demographics search finds one person (PDQm, ITI-78). |
| 6 | FerroFED | It resolves the patient through FerroPIX as its PIXm Manager, then one query, sent once, is answered from both nodes, and each row names the node it came from. |

The patient summary FerroFED builds from both nodes, with codes
translated through FerroTERM, joins once the FerroFED and FerroPIX releases
that serve it are published
([#66](https://github.com/FerroHEALTH/FerroHEALTH/issues/66)).
FerroTASK is not in the lane yet
([#217](https://github.com/FerroHEALTH/FerroHEALTH/issues/217)).

Every product checks its callers as it would in a deployment. The lane runs
a development OpenID Provider, the one FerroPIX's quickstart runs, and gets
an access token from it for each call to FerroFED, FerroBRIDGE and FerroPIX.
The FerroEHR nodes take their quickstart's Basic user. Every product's usage
report is switched off, and all data are invented for the test.

### Running the lane on your own machine

You need Docker with Compose, `curl`, `jq` and `openssl`, and room for up to ten
containers. Nothing is built: Compose pulls each published image.

```sh
git clone https://github.com/FerroHEALTH/FerroHEALTH.git
cd FerroHEALTH
e2e/family/run.sh
```

The script prints each call it makes. A failure prints one line naming the
product and the call, the answer it got and the logs of the stack, and the
script exits `1`. It stops and removes the stack at the end; add `--keep` to
leave it running and call the products yourself on the loopback ports the
compose file lists.

### How the pins follow the releases

The compose file names each image by its release and by the digest of that
release's image, so a run uses exactly the images it names. Every six hours
the family site's refresh workflow reads each product's latest release, asks
the container registry for the digest of its image, and opens one pull
request that moves every pin that changed, with the lane run on it. A
release whose image is not published yet keeps the old pin until the next
run. The same check runs at the start of every lane run and reports a pin
that is behind.
