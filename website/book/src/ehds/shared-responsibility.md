# The EHDS EHR system: shared responsibility

Revised 2026-12-24.

Almost every obligation in EU and national health-data law rests on the
controller, and where the EHR system is operated on that controller's behalf,
on the processor. Software supplies technical measures. It cannot hold a legal
basis, sign a processing agreement, notify a supervisory authority or run a
management system.

This page draws that line obligation by obligation for the EHR system that
FerroEHR and FerroBRIDGE form together, so you can see which part of the work
the software has done and which part stays with you. No openEHR specification
governs any of it; the division follows the legal texts each row links.
Links to `ferroehr.eu/docs/dev/` go to the book of FerroEHR's next release,
which documents what the released book does not yet.

> [!WARNING]
> Each row links the publisher's text of the provision it cites. The exact EU
> and national texts these tables were checked against are vendored in the
> FerroEHR repository under
> [`docs/law/`](https://github.com/FerroHEALTH/FerroEHR/tree/main/docs/law),
> each at a named consolidation with its digest and licence. This page is not
> legal advice, and it does not tell you whether your deployment satisfies any
> obligation.

## How to read the tables

Each row names one obligation and links its official source. The middle
column is what the software provides, linked to the page of FerroEHR's book
that documents it, or to the open issue when the control is planned rather
than shipped. FerroEHR is the store and the logging component of the system,
so most measures are FerroEHR's; a row names FerroBRIDGE where the measure is
FerroBRIDGE's, and FerroBRIDGE's book documents none of its side yet. The
right column is the work that stays with the deploying organisation. A
route is written as FerroEHR's book writes it: `{ext}` is the base of
FerroEHR's own extensions, outside the openEHR base path, and its
[admin API page](https://ferroehr.eu/docs/latest/operations-admin-apis.html#where-these-routes-live-and-what-gates-them)
gives it in full.

"Nothing" in the middle column is a real answer and appears wherever it is
the true one. The live status of every control FerroEHR declares is on its
[control matrix](https://ferroehr.eu/docs/latest/compliance/control-matrix.html),
generated from its tracker.

## When Cadasto B.V. is also your processor

Cadasto B.V. is the manufacturer of each FerroEHR and FerroBRIDGE release.
Whether it is also your processor depends on who runs the deployment:

- **Self-hosted.** You run the deployment, or a processor of your choosing
  runs it for you. Cadasto B.V. supplies the software and processes no
  personal data on your behalf, so it is not your processor (GDPR Art. 4(8)
  defines a processor as one "which processes personal data on behalf of the
  controller").
- **Hosted by Cadasto B.V.** Cadasto B.V. runs the deployment as a service
  for you. It is then also your processor, and Art. 28(3) has that processing
  "governed by a contract or other legal act" binding it with regard to you.

Where a row says "the processor", it means whoever runs the deployment for
you. What a product sends out on its own by default is stated in its book:
FerroEHR's is its
[usage report](https://ferroehr.eu/docs/latest/usage-report.html), which
Cadasto B.V. receives as controller for its own purposes.

## GDPR

Every row below cites
[Regulation (EU) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj). The
duties in it belong to the controller and the processor. The middle column is
only the technical measure FerroEHR supplies toward one of them.

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [Art. 5(1)(e)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) storage limitation | Audit-trail retention as a configured period, and irreversible [physical deletion](https://ferroehr.eu/docs/latest/operations-admin-apis.html#physical-deletion) of an EHR through the admin API | Set the retention schedule and execute it; openEHR versions are append-only until you delete the record |
| [Art. 5(2)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) accountability | An [audit trail](https://ferroehr.eu/docs/latest/audit.html) of every access, openEHR's own contribution and audit chain on every write, and a published [conformance record](https://ferroehr.eu/docs/latest/conformance.html) | Retain the evidence and be able to produce it on demand |
| [Art. 6 and Art. 9(2)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) legal basis and the condition for health data | Nothing. Software cannot hold a legal basis | Establish the basis and the Art. 9(2) condition, per purpose, before data is entered |
| [Art. 24 and Art. 25](https://eur-lex.europa.eu/eli/reg/2016/679/oj) responsibility, and protection by design and by default | Deny-by-default [authorization](https://ferroehr.eu/docs/latest/security.html#authorization), per-EHR access settings, tenancy that fails closed, audit on by default | Choose the restrictive settings, and document why the chosen configuration is appropriate |
| [Art. 28(3)(e) to (h)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) what a processor's contract must let it do | The rights operations in the rows below for (e); the trail, the [threat model](https://ferroehr.eu/docs/latest/threat-model.html) and the published control documentation for (f); [EHR Extract export](https://ferroehr.eu/docs/latest/beyond-core/messaging.html#exporting-an-ehr) and [physical deletion](https://ferroehr.eu/docs/latest/operations-admin-apis.html#physical-deletion) at the end of service for (g); `GET {ext}/admin/config`, the trail and verifiable [release artifacts](https://ferroehr.eu/docs/latest/verifying-releases.html) as the evidence (h) asks for | Conclude the processing agreement with whoever operates the deployment, and audit them |
| [Art. 30](https://eur-lex.europa.eu/eli/reg/2016/679/oj) records of processing activities | The effective configuration as a redacted tree at `GET {ext}/admin/config`, and this book as a description of what the software does | Write and maintain the record; only you know the purposes, the recipients and the transfers |
| [Art. 32](https://eur-lex.europa.eu/eli/reg/2016/679/oj) security of processing | TLS 1.3 with optional [mutual authentication](https://ferroehr.eu/docs/dev/audit-integrity.html#node-authentication-iti-19-mutual-tls), [authentication and access control](https://ferroehr.eu/docs/latest/security.html), per-version [signing](https://ferroehr.eu/docs/latest/signing/index.html), a tamper-evident audit chain, [domain-separated database roles](https://ferroehr.eu/docs/latest/security.html#the-pseudonymisation-boundary) | Supply everything below the application: the database, its backups, the network, the platform. See [Cluster hardening](https://ferroehr.eu/docs/latest/installation/kubernetes-hardening.html) |
| [Art. 32(1)(d)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) regularly testing the measures | A [storage-integrity sweep and rebuild](https://ferroehr.eu/docs/dev/storage-admin-apis.html#storage-integrity), an [audit-chain verification query](https://ferroehr.eu/docs/dev/audit-integrity.html#tamper-evidence), and a [conformance suite](https://ferroehr.eu/docs/latest/conformance.html) that runs against your own server | Schedule the checks, alert on their output, and test your restore |
| [Art. 33(3)(a) and 34(3)(a)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) breach notification, and the measures that remove the duty to tell patients | The evidence a breach assessment needs: who read what, when, per patient and per agent, and whether the trail itself is intact | Detect, assess and notify within the deadlines. 34(3)(a) lifts the duty to inform patients only where the measures were applied to the data affected, and the application seals national identifiers only, so encryption of clinical content at rest is the database's and the disk's. The regulation says nothing about encryption at rest; the measure is yours to choose |
| [Art. 12(3)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) act on a rights request within one month, electronically | Every right below is served by an API call, so the answer is produced in the run that handles the request | Start the clock at receipt, verify the requester, and use the two-month extension only with the reasons the article asks for |
| [Art. 15 and 20](https://eur-lex.europa.eu/eli/reg/2016/679/oj) access, a copy, and portability | The full record over the openEHR REST API in canonical JSON or XML, the [simplified FLAT and STRUCTURED formats](https://ferroehr.eu/docs/latest/using-the-api/content-negotiation.html#simplified-formats-flat-and-structured), and [EHR Extract export](https://ferroehr.eu/docs/latest/beyond-core/messaging.html#exporting-an-ehr) for a whole record, which another openEHR system imports directly; the recipients of 15(1)(c) from the [per-patient trail search](https://ferroehr.eu/docs/dev/audit-integrity.html#retrieving-audit-records-iti-81) | Authenticate the data subject and build the patient-facing route. The purposes and the storage period of 15(1) come from your own records, and the portability right reaches consent-based or contract-based processing only (20(3) excludes a public-interest task) |
| [Art. 16 and 17](https://eur-lex.europa.eu/eli/reg/2016/679/oj) rectification and erasure | Versioned correction with the prior version retained, which is the supplementary statement Art. 16 allows, and [physical, irreversible deletion](https://ferroehr.eu/docs/latest/operations-admin-apis.html#physical-deletion) of an EHR and everything it owns, over the primary and the cold archival tier alike | Decide how an erasure request interacts with the medical record-keeping duty and with the Art. 17(3) grounds, record the decision, and reach the backups and the copies outside the CDR |
| [Art. 18 and 21](https://eur-lex.europa.eu/eli/reg/2016/679/oj) restriction and objection | A [restriction register](https://ferroehr.eu/docs/latest/compliance/retention.html#restriction-of-processing) at whole-EHR or single-object grain, with the marked object refused on every read, query, export, event and write path while its stored rows stay untouched, and its lift stamped rather than erased ([#3324](https://github.com/FerroHEALTH/FerroEHR/issues/3324)); a [research objection](https://ferroehr.eu/docs/latest/compliance/retention.html#objection-to-research-processing) under Art. 21(6) that removes the record from population queries, exports and the event stream while leaving reads for care untouched ([#3325](https://github.com/FerroHEALTH/FerroEHR/issues/3325)) | Decide when to set them, record the ground, hold the restriction in the systems around the CDR, and tell the subject before lifting it |
| [Art. 19](https://eur-lex.europa.eu/eli/reg/2016/679/oj) telling each recipient about a rectification, erasure or restriction | An access record for every read and export naming the agent, the patient, the action, the outcome and the time, so the recipient list is answerable from the [trail](https://ferroehr.eu/docs/dev/audit-integrity.html#retrieving-audit-records-iti-81) | Send the communications, and name the recipients to the subject on request. The trail records who received data; it notifies nobody, and the regulation sets no retention period for an access log, so how far back the list reaches is the retention you configure |
| [Art. 35](https://eur-lex.europa.eu/eli/reg/2016/679/oj) data protection impact assessment | A [DPIA page](https://ferroehr.eu/docs/latest/security/dpia.html) to assess against (processing description, data categories per schema, roles, retention, risk register, shipped controls by issue), [records of processing](https://ferroehr.eu/docs/latest/security/records-of-processing.html) pre-filled with what the software does, and a [go-live checklist](https://ferroehr.eu/docs/latest/security/go-live-checklist.html) | Run the DPIA and keep it current. It is the controller's, and no supplier document replaces it |
| [Art. 4(5)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) pseudonymisation | Clinical data, demographic data and the EHR id / subject cross-reference live in three separate schemas with non-overlapping `NOINHERIT` roles, and the server refuses to boot if a role reaches across ([the boundary](https://ferroehr.eu/docs/latest/security.html#the-pseudonymisation-boundary)). The cross-reference (which party and which subject identifier name which EHR, the openEHR Service Model's EHR Index) is resolved only through the `linkage` pool, every resolution, merge and split an audited linkage access record ([#3158](https://github.com/FerroHEALTH/FerroEHR/issues/3158), [#3345](https://github.com/FerroHEALTH/FerroEHR/issues/3345)); the clinical schema keeps only the guarded `EHR_STATUS` subject pair the openEHR wire binds to, and deleting an EHR removes the cross-reference rows naming it | Give the demographic and linkage pools their own DSNs, restrict who may resolve, and hold any additional information outside the CDR to the same standard |
| [Art. 89(1)](https://eur-lex.europa.eu/eli/reg/2016/679/oj) research safeguards, and anonymising where the purpose allows it | [Cohort queries](https://ferroehr.eu/docs/latest/querying-aql.html#cohort-queries-across-the-pseudonymisation-boundary) that answer a research question as an aggregate, withheld below the configured small-cell threshold; secondary use leaves the repository through the FerroBRIDGE product to the OMOP CDM, pseudonymised per permit there; the repository's side of that path (the restriction, objection and retention marks every export honours, a resumable batch export, an access event per export) is planned in [#3379](https://github.com/FerroHEALTH/FerroEHR/issues/3379) | Decide whether the purpose can be met without identification and take that route where it can. Until the export lands, secondary use runs on the primary store |

## EHDS

[Regulation (EU) 2025/327](https://eur-lex.europa.eu/eli/reg/2025/327/oj)
is in force, and its operative obligations apply from the dates its own final
provisions carry. No row below claims conformity with any of them.

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [Chapter II](https://eur-lex.europa.eu/eli/reg/2025/327/oj), primary use and the patient's sight of who accessed their data | An access trail of every read, write and refusal, [searchable by patient and by agent](https://ferroehr.eu/docs/dev/audit-integrity.html#retrieving-audit-records-iti-81), and a [subject-scoped read grant](https://ferroehr.eu/docs/dev/installation/config-authz.html#authzrbac) sized for a patient portal | Build the patient-facing access route on that grant and authenticate the person; the product serves one subject's log to it, never every patient's |
| [Art. 8 and Art. 11(5)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), the person's restriction of access by health professionals and the emergency override in the person's vital interests | The [restriction of access](https://ferroehr.eu/docs/dev/access-control.html#restriction-of-access-by-health-professionals-ehds-art-8): recorded on the person's instruction for a whole EHR or one object, restricted data reads as absent to every professional route, query and export, and only the configured emergency access role declaring an emergency purpose reads it; the access record carries the [emergency mark](https://ferroehr.eu/docs/dev/ehds-logging.html#justified-and-emergency-access), which the person sees through the subject-scoped retrieval | Record the restriction when the person asks, tell them it may affect their care (Art. 8, second paragraph), configure the emergency role and the agreed emergency codes, and follow the rules and safeguards your Member State sets (Art. 8, fourth paragraph) |
| [Chapter III](https://eur-lex.europa.eu/eli/reg/2025/327/oj), EHR systems: the two harmonised software components, technical documentation, the information sheet and instructions for use, the declaration of conformity | The logging component, with a status and evidence per Annex II requirement on the [EHDS readiness page](https://ferroehr.eu/docs/latest/compliance/ehds-readiness.html); the [technical documentation](https://ferroehr.eu/docs/latest/compliance/technical-documentation.html), the [information sheet](https://ferroehr.eu/docs/latest/compliance/information-sheet.html) and the [instructions for use](https://ferroehr.eu/docs/latest/compliance/instructions-for-use.html) of each release, kept by Cadasto B.V. as manufacturer. The interoperability component is FerroBRIDGE's, and the exchange format waits on implementing acts under Article 15(1). From the first FerroBRIDGE release that carries [FerroBRIDGE#1377](https://github.com/FerroHEALTH/FerroBRIDGE/issues/1377), FerroBRIDGE records each access to its FHIR facade, naming the natural person FerroEHR's record of the bridge's call cannot ([the access record](https://ferrobridge.eu/docs/operate/access-record.html)) | Configure the deployment as the instructions for use say, and when you run FerroBRIDGE's FHIR facade, turn on its `[audit]` section and run the Audit Record Repository it sends to. A self-hosted deployment of an unmodified release puts Cadasto B.V.'s product into service and leaves the manufacturer's duties with Cadasto B.V.; in a deployment Cadasto B.V. hosts, it carries them as manufacturer and operator |
| [Chapter IV](https://eur-lex.europa.eu/eli/reg/2025/327/oj), secondary use | [AQL](https://ferroehr.eu/docs/latest/querying-aql.html) over the stored record and a [change-event outbox](https://ferroehr.eu/docs/latest/beyond-core/amqp.html); the batch export the FerroBRIDGE OMOP load consumes, filtered by the restriction and objection marks, is planned in [#3379](https://github.com/FerroHEALTH/FerroEHR/issues/3379) | Deal with the health data access body and carry the data holder's duties |

### Chapter II, right by right

Annex II 1.3 asks that the system's interoperability, safety and security
features uphold the rights Chapter II gives natural persons. Most of those
rights are exercised through the electronic health data access services each
Member State establishes (Art. 4(1)) and the health professional access
services (Art. 12); the EHR system stores the data those services read and
write. The table names, for each right, the part the EHR system has to
provide for the service to serve it, whether FerroEHR provides that part, and
what stays with the deployer or the Member State. A part FerroEHR does not
provide yet has its own open issue.

| Right | What the EHR system must provide | What FerroEHR provides | What the deployer or the Member State serves |
|---|---|---|---|
| [Art. 3(1)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), access to one's own priority-category data immediately after registration | The person's record readable by the access service as soon as it is committed | Every committed version is readable at once over the openEHR REST API and AQL, and a [patient-context token](https://ferroehr.eu/docs/dev/access-control.html#a-patients-own-ehr) reaches one patient's EHR only | The Member State's access service: identifying the person, the readable consolidated presentation, free of charge |
| [Art. 3(2)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), an electronic copy in the European exchange format | The record exported in the exchange format | The whole record in canonical openEHR and as an [EHR Extract](https://ferroehr.eu/docs/latest/beyond-core/messaging.html#exporting-an-ehr); the exchange format is FerroBRIDGE's interoperability component, and the format itself waits on the Art. 15(1) implementing acts | The download in the access service |
| [Art. 3(3)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), a Member State's delay of access until a professional has explained the data | A mark that withholds newly registered data from the person, and from every route they reach it through, until released | The [delayed access](https://ferroehr.eu/docs/dev/access-control.html#delayed-access-by-the-person-ehds-art-33) under [`[access_delay]`](https://ferroehr.eu/docs/dev/installation/config-auth.html#the-access-delay-register), off by default: a new composition in a listed category reads as absent to any request that may be the person's, for at most the configured period; professionals read it as before. The treating professional releases it with `POST {ext}/ehr/{ehr_id}/versioned_composition/{versioned_object_uid}/access-delay/release`, and every hold ends by itself when its period passes. Which request counts as the person's is the family's rule in FerroSMART's `ferrohealth-smart`. Merged in [FerroEHR#4509](https://github.com/FerroHEALTH/FerroEHR/pull/4509) for FerroEHR's next release | The Member State's rule on whether, for which information and for how long (Art. 3(3) with GDPR Art. 23): turn the delay on only where that rule provides it, and list its categories and period. The professional who explains the data and releases it |
| [Art. 4(2)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), proxy access by an authorised person or a legal representative | Access decided on a token that names the person whose data is read | The patient scope: a token's patient claim scopes every request to that person's EHR, whoever holds the token, and every access record names the actor and the patient | The Member State's proxy service: the authorisations, their scope and duration, and the representative's identity |
| [Art. 5](https://eur-lex.europa.eu/eli/reg/2025/327/oj), inserting information in one's own EHR, distinguishable, without altering what professionals entered | Writes by the person marked as theirs, and a refusal of any change by the person to data a professional committed | [Information a person inserts](https://ferroehr.eu/docs/dev/access-control.html#information-a-person-inserts-ehds-art-5): every version a token with only `patient/` scopes commits records `PARTY_SELF` as committer, written by the server whatever the request names, and the contribution list flags it `inserted_by_person`; an update or deletion by the person of a version anyone else committed is refused with 403. Merged in [FerroEHR#4510](https://github.com/FerroHEALTH/FerroEHR/pull/4510) for FerroEHR's next release | The access service's insert route: give it `patient/` scopes only and clinicians' applications `user/` scopes, decide which templates the person may write, and show the person's entries to readers as theirs |
| [Art. 6](https://eur-lex.europa.eu/eli/reg/2025/327/oj), rectification requested online | A correction that keeps what it corrects | Versioned correction with the prior version retained, attributed to the committer | The online request in the access service, and the controller's check with a health professional |
| [Art. 7](https://eur-lex.europa.eu/eli/reg/2025/327/oj), portability to another provider, cross-border and to a social security recipient | The record, whole or in part, exported without hindrance from the system's manufacturer | The REST API, AQL and the [EHR Extract](https://ferroehr.eu/docs/latest/beyond-core/messaging.html#exporting-an-ehr), with no fee and no export gate (Annex II 2.6); the exchange format and the cross-border transmission are FerroBRIDGE's and MyHealth@EU's | Transmitting it to the recipient the person names, one-way for social security (Art. 7(3)) |
| [Art. 8 and Art. 11(5)](https://eur-lex.europa.eu/eli/reg/2025/327/oj), restricting professionals' access, invisible to them, with the vital-interest override | A restriction that hides data from professional routes and does not show it exists, and an override that is recorded | The [restriction of access](https://ferroehr.eu/docs/dev/access-control.html#restriction-of-access-by-health-professionals-ehds-art-8) and the emergency mark, as in the row above | As in the row above |
| [Art. 9](https://eur-lex.europa.eu/eli/reg/2025/327/oj), information on every access by health professionals, for at least three years | A record of every access naming the provider or person, the time and the data accessed, kept three years and retrievable for the person | The [access log](https://ferroehr.eu/docs/dev/ehds-logging.html#the-ehds-logging-elements-mapped), a three-year retention floor in every Member State, a [subject-scoped retrieval](https://ferroehr.eu/docs/dev/audit-integrity.html#retrieving-audit-records-iti-81) a patient portal can hold, and the syslog and FHIR feeds a notification service can read. While an Art. 3(3) hold lasts, the subject-scoped retrieval leaves out every record that names the held composition, its hold included, and shows them unchanged once the hold ends; the filter is FerroAUDIT's `ehds-logging` (FerroEHR#4509) | The access service's presentation and the automatic notifications; the Member State's exceptions (Art. 9(3)). The hold does not filter the feeds or the change-event stream, so a notification built on either must hold back what is held |
| [Art. 10](https://eur-lex.europa.eu/eli/reg/2025/327/oj), opting out of access through the services of Art. 4 and Art. 12, where a Member State's law provides for it | A reversible mark that refuses access through those services, with access in vital interests where the Member State allows it (Art. 10(2)) | Nothing yet: an opt-out mark is planned in [FerroEHR#4516](https://github.com/FerroHEALTH/FerroEHR/issues/4516). The Art. 8 whole-EHR restriction is a different right: it reaches every professional route, leaves the person's own access open, and is invisible to providers, which an opt-out need not be | Whether the right exists at all (Art. 10(1)), and its rules and safeguards (Art. 10(2)); where the Member State enforces the opt-out in its own services, nothing reaches the repository |

## CRA

[Regulation (EU) 2024/2847](https://eur-lex.europa.eu/eli/reg/2024/2847/oj)
puts its duties on the manufacturer of a product with digital elements, which
for each release of each FerroHEALTH product is Cadasto B.V. The
[Cyber Resilience Act](../cra.md) page states the position.

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [Art. 13 and Annex I](https://eur-lex.europa.eu/eli/reg/2024/2847/oj), the essential cybersecurity requirements and the manufacturer's obligations, from 11 December 2027 | The [CRA risk assessment](https://ferroehr.eu/docs/latest/compliance/cra-risk-assessment.html), point by point against Annex I, with the evidence and the open work | Run the newest release, apply security updates, and keep the security environment the [intended purpose](https://ferroehr.eu/docs/latest/compliance/intended-purpose.html#the-security-environment-ferroehr-assumes) assumes |
| [Art. 14](https://eur-lex.europa.eu/eli/reg/2024/2847/oj), reporting actively exploited vulnerabilities and severe incidents, since 11 September 2026 | Cadasto B.V. notifies the CSIRT and ENISA ([complaints, incidents and vulnerabilities](../post-market.md)) | Report what you see to Cadasto B.V.; your own NIS2 and GDPR notifications stay yours |
| [Art. 13(8)](https://eur-lex.europa.eu/eli/reg/2024/2847/oj), the support period | Only the newest release is supported; security fixes ship in new releases for at least five years after each release, with the end month in the release notes | Upgrade to the newest release when one is published; upgrading is free |

## National law

The sections above apply to every EU deployment. This one is a single
country's law on top of them, three countries so far: the division a
deployment reads is "the EU layer, plus my own jurisdiction".
The compliance overview says what adding another takes
([National law](https://ferroehr.eu/docs/latest/compliance/index.html#national-law)).

### The Netherlands

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [UAVG Art. 30](https://wetten.overheid.nl/BWBR0040940), the exception for health data | Access control at the record and attribute level, with every use audited | Establish that your processing falls inside the exception, per role and per purpose |
| [UAVG Art. 46](https://wetten.overheid.nl/BWBR0040940), processing a national identification number | National identifiers sealed at rest under the instance's identifier-protection key in the demographic domain, resolved only through the demographic role, every resolution recorded as a linkage access without the value | Hold the statutory authorisation before a BSN enters the store, and restrict who may resolve |
| [Wabvpz Art. 4 to 9](https://wetten.overheid.nl/BWBR0023864), use and verification of the BSN | Nothing. FerroEHR performs no BSN verification and consults no index | Verify identity and the BSN in your own systems before data reaches the CDR |
| [Wabvpz Art. 15d](https://wetten.overheid.nl/BWBR0023864), electronic access and copy for the patient | The full record over the REST API, and [EHR Extract export](https://ferroehr.eu/docs/latest/beyond-core/messaging.html) | Authenticate the patient and build the route; the CDR has no patient-facing interface |
| [Wabvpz Art. 15e](https://wetten.overheid.nl/BWBR0023864), a record of who made data available and who consulted it | An [ATNA trail](https://ferroehr.eu/docs/latest/audit.html) recording the agent, the patient, the action, the outcome and the time, retrievable per patient | Render it for the patient, set retention, and review it |
| [BW Book 7, Art. 454](https://wetten.overheid.nl/BWBR0005290), the medical treatment contract's record-keeping duty | Append-only version history, so a correction never destroys the prior version | Set the retention schedule the article requires, and reconcile it with erasure requests |

### The Netherlands: NEN

The [NEN 7510 family](https://www.nen.nl/zorg-welzijn/ict-in-de-zorg/informatiebeveiliging-in-de-zorg)
is where the split is sharpest. A management-system standard cannot be met by
a product at all.

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [NEN 7510-1](https://www.nen.nl/nen-7510-1-2024-nl-331311), the information security management system | Technical controls an ISMS can point at, each documented with its residual risk in the [threat model](https://ferroehr.eu/docs/latest/threat-model.html) | Run the ISMS: scope, risk assessment, policy, internal audit, management review |
| [NEN 7510-2](https://www.nen.nl/nen-7510-2-2024-nl-331314), the controls | [Access control](https://ferroehr.eu/docs/latest/security.html), [audit logging](https://ferroehr.eu/docs/latest/audit.html), cryptography in transit and for [version signatures](https://ferroehr.eu/docs/latest/signing/index.html), [supply-chain verification](https://ferroehr.eu/docs/latest/verifying-releases.html) | Everything organisational: personnel, physical security, supplier management, continuity |
| [Certification](https://www.nen.nl/certificatie-en-keurmerken-nen-7510) against NEN 7510 | Nothing. A product cannot be certified against a management-system standard, and FerroEHR makes no such claim | Obtain and maintain the certificate for your organisation |
| [NEN 7512](https://www.nen.nl/nen-7512-2022-nl-297137), the trust basis for data exchange | [Mutually authenticated TLS](https://ferroehr.eu/docs/dev/audit-integrity.html#node-authentication-iti-19-mutual-tls), OAuth2 and OIDC with an [enterprise identity provider](https://ferroehr.eu/docs/latest/identity-providers.html), [SMART App Launch](https://ferroehr.eu/docs/latest/smart-app-launch.html) | Agree the trust basis with each counterparty, and operate the certificate estate |
| [NEN 7513](https://www.nen.nl/nen-7513-2018-nl-245399), logging actions on electronic patient records | An [audit trail](https://ferroehr.eu/docs/latest/audit.html) of every operation including refusals, in FHIR `AuditEvent` and DICOM PS3.15 form, hash-chained in the database | Map the recorded fields onto the standard's own list, set retention, and review the trail |

### Germany

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [BDSG § 22 Abs. 2](https://www.gesetze-im-internet.de/bdsg_2018/__22.html), appropriate and specific measures for health data: traceability, access restriction, pseudonymisation, encryption | Versioned writes with contribution and audit, an [access trail](https://ferroehr.eu/docs/latest/audit.html), deny-by-default [authorization](https://ferroehr.eu/docs/latest/security.html#authorization), the pseudonymisation boundary, TLS and sealed identifiers | Choose the measures, establish the lit. b ground, and keep the processing under persons bound by professional secrecy |
| [BDSG § 27 Abs. 3](https://www.gesetze-im-internet.de/bdsg_2018/__27.html), identifying characteristics stored separately for research, rejoined only as the purpose requires | Separate clinical, demographic and linkage schemas, and [cohort queries](https://ferroehr.eu/docs/latest/querying-aql.html#cohort-queries-across-the-pseudonymisation-boundary) that cross on identifiers only | Decide when to anonymise, and hold the balancing test |
| [SGB V §§ 346 to 348](https://www.gesetze-im-internet.de/sgb_5/__347.html), writing treatment data into the ePA once it is held in interoperable form | Template-structured records, the REST API and [EHR Extract export](https://ferroehr.eu/docs/latest/beyond-core/messaging.html) | Operate the transport into the ePA, the connector and the information objects |
| [SGB V § 339 Abs. 3](https://www.gesetze-im-internet.de/sgb_5/__339.html) and [§ 352](https://www.gesetze-im-internet.de/sgb_5/__352.html), credential-bound access with a log of who accessed what, under a closed role matrix | Role- and attribute-based authorization and an [access trail](https://ferroehr.eu/docs/latest/audit.html) naming agent, roles, patient, action and outcome | Bind the identity provider to the HBA and SMC-B; the sections bind the ePA, which the CDR is not |
| [SGB V § 309](https://www.gesetze-im-internet.de/sgb_5/__309.html), the TI access log with attempts, three years' retention and deletion on expiry | A trail that records attempts and refusals, `retention_days` and the [retention reaper](https://ferroehr.eu/docs/dev/ehds-logging.html#retention-and-who-chooses-it) | Set the retention owed; the section binds TI application controllers, not a CDR outside the TI |
| [GDNG § 6](https://www.gesetze-im-internet.de/gdng/__6.html), own-data secondary use under pseudonymisation, a rights-and-roles concept, logging and a thirty-year limit | Per-domain roles, cohort queries with small-cell suppression, an access record per query with `purpose` and `legal_basis`; the export to the FerroBRIDGE OMOP load, where pseudonymisation per permit happens, is planned in [#3379](https://github.com/FerroHEALTH/FerroEHR/issues/3379) | Write the rights-and-roles concept, publish the purposes, run the clock, answer subjects from the trail |
| [§ 203 StGB Abs. 3 and 4](https://www.gesetze-im-internet.de/stgb/__203.html), necessity-bounded access for those who keep the systems running, and the duty to bind them to secrecy | Separate operational [surfaces](https://ferroehr.eu/docs/latest/security.html#operational-surfaces-what-is-reachable-and-by-whom), audited admin reads, one database role per domain | Bind operators and subcontractors to secrecy in writing, and route support so it needs no standing read of clinical content |

### Switzerland

Switzerland is not an EU member state: the GDPR rows above do not apply to a
Swiss deployment, and the [DSG](https://www.fedlex.admin.ch/eli/cc/2022/491/de)
takes their place.

| Obligation | What FerroEHR provides | What the deploying organisation does |
|---|---|---|
| [DSG Art. 7](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_7), data protection by design and by default | Deny-by-default [authorization](https://ferroehr.eu/docs/latest/security.html#authorization), a `production` [deployment profile](https://ferroehr.eu/docs/latest/installation/configuration.html#deploymentprofile) that refuses missing separations | Choose the restrictive settings where the shipped default favours compatibility |
| [DSG Art. 8](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_8) with [DSV Art. 3](https://www.fedlex.admin.ch/eli/cc/2022/568/de#art_3), the minimum security measures | Need-to-know authorization, one database role per domain, TLS 1.3, attributed versioned writes, an [access trail](https://ferroehr.eu/docs/latest/audit.html) with refusals, [signed releases](https://ferroehr.eu/docs/latest/verifying-releases.html) | Backup and restore, patching, breach detection and everything below the application |
| [DSV Art. 4](https://www.fedlex.admin.ch/eli/cc/2022/568/de#art_4), logging including reads, kept at least a year separately from the processing system | The trail with every operation and its actor, time and outcome, and [forwarding sinks](https://ferroehr.eu/docs/dev/ehds-logging.html#getting-the-log-out) that put a copy outside the CDR | Forward the trail, set the retention at a year or more, restrict who reads it |
| [DSG Art. 12](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_12), the register of processing activities | The effective configuration at `GET {ext}/admin/config` and [records of processing](https://ferroehr.eu/docs/latest/security/records-of-processing.html) pre-filled with what the software does | Write and maintain the register; DSV Art. 24 leaves no small-organisation exemption for a clinical repository |
| [DSG Art. 22](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_22), the impact assessment for large-scale processing of sensitive data | The [DPIA page](https://ferroehr.eu/docs/latest/security/dpia.html) with the technical description, the risk register and the controls by issue | Run the assessment; it is the controller's |
| [DSG Art. 25](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_25) and [Art. 28](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_28), the right of access within 30 days and data portability in a common electronic format | The full record over the REST API, the [EHR Extract](https://ferroehr.eu/docs/latest/beyond-core/messaging.html), the published openEHR formats, and a [per-patient search of the trail](https://ferroehr.eu/docs/dev/audit-integrity.html#retrieving-audit-records-iti-81) for the recipients | Identify the requester, render the answer understandably, route it, and meet the deadline |
| [DSG Art. 31 Abs. 2 lit. e](https://www.fedlex.admin.ch/eli/cc/2022/491/de#art_31), research on anonymised data, with measures against identifiability meanwhile | Separate clinical, demographic and linkage schemas and [cohort queries](https://ferroehr.eu/docs/latest/querying-aql.html#cohort-queries-across-the-pseudonymisation-boundary) with small-cell suppression; the export to the FerroBRIDGE OMOP load, where pseudonymisation per permit happens, is planned in [#3379](https://github.com/FerroHEALTH/FerroEHR/issues/3379) | Decide when anonymisation is possible and hold the research ground |
| [EPDG Art. 10](https://www.fedlex.admin.ch/eli/cc/2017/203/de#art_10) and [EPDV Art. 10 and 12](https://www.fedlex.admin.ch/eli/cc/2017/204/de#art_10), the certified community's logging, storage, encryption and residency duties | [IHE ATNA](https://ferroehr.eu/docs/latest/audit.html) events over ITI-20 with ITI-19 mutual TLS, ITI-81 retrieval, the record in published formats, a self-hosted deployment | Feed the EPD through a certified community; the duties bind the community, which the CDR is not |

## What this page does not do

It does not tell you whether your deployment satisfies any of these
obligations. That depends on your legal basis, your organisation, your
infrastructure and your operating practice, none of which a supplier can see.

The companion guidance is in FerroEHR's book: the
[DPIA page](https://ferroehr.eu/docs/latest/security/dpia.html), the
[records of processing](https://ferroehr.eu/docs/latest/security/records-of-processing.html),
the [go-live checklist](https://ferroehr.eu/docs/latest/security/go-live-checklist.html),
the [compliance overview](https://ferroehr.eu/docs/latest/compliance/index.html)
with the legal sources, and the
[threat model](https://ferroehr.eu/docs/latest/threat-model.html) with the
risk that survives each control.
