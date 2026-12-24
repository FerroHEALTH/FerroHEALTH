# Revisions

Revised 2026-10-26.

Every change to a page of this book is a revision, dated on the page itself
and listed here, newest first. A product release that relies on a page names
the page and the date of its revision, for example "the FerroHEALTH security
policy, revised 2026-10-08", and the text of that revision stays in the
[history of this book](https://github.com/FerroHEALTH/FerroHEALTH/commits/main/website/book/src).
A correction of a typing error that changes no statement needs no revision.

`scripts/checks/book-revisions.sh` holds the two in step: every page carries a
revision date, and the newest row here for each page carries the same date.

| Date | Page | Change |
|---|---|---|
| 2026-12-24 | [How the products fit together](architecture.md) | FerroFED does not read documents from FerroBRIDGE, so the table has no such row. A clinical HL7 Version 2 message reaches the record through a mapping the deployment loads. |
| 2026-12-24 | [How the products fit together](architecture.md) | The table names every call between the products: who asks FerroPIX, FerroTERM and FerroBRIDGE, and whom FerroPIX tells of a change. FerroEHR looks the subject of an EHR up at FerroPIX over PIXm. FerroUI is an npm package, and its consoles are React pages their server draws. |
| 2026-12-24 | [FerroHEALTH documentation](index.md) | FerroUI is an npm package, which also holds what the public sites are built with. |
| 2026-12-24 | [The EHDS EHR system: readiness](ehds/readiness.md) | The links to pages FerroEHR's released book does not hold go to the book of its next release, and the page says so. |
| 2026-12-24 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | The links to pages FerroEHR's released book does not hold go to the book of its next release, and the page says so. |
| 2026-12-24 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | The links to pages FerroEHR's released book does not hold go to the book of its next release, and the page says so. |
| 2026-12-24 | [Annex III 1: a detailed description of the EHR system](ehds/annex-iii-1-description.md) | The links to pages FerroEHR's released book does not hold go to the book of its next release, and the page says so. |
| 2026-12-24 | [The EHDS EHR system: technical documentation](ehds/technical-documentation.md) | The link to FerroEHR's support page goes to the book of its next release. |
| 2026-12-15 | [How the products fit together](architecture.md) | FerroTASK is released and drawn solid, so the family is seven products: it runs work plans to FerroHEALTH's Task Planning draft and decision modules to its CDS draft, answers an EPD over CDS Hooks, calls FerroEHR over ITS-REST and AQL and FerroTERM for its terminology functions, and has an operator console whose operations area is built and whose definitions area is planned; FerroAUDIT, FerroUI and FerroSYS name it among their users. |
| 2026-12-15 | [FerroHEALTH documentation](index.md) | FerroTASK is released and joins the products, which are seven. |
| 2026-12-15 | [Licensing and trademarks](licensing.md) | FerroTASK's hosted-service exclusion is listed with the other products'. |
| 2026-12-15 | [Security](security.md) | FerroTASK's row states the support of a released product: the newest release only, with fixes for five years after each release. |
| 2026-12-09 | [Security](security.md) | FerroTASK, which has no release yet, gains a row: its `SECURITY.md` names private reporting and security@cadasto.com, the family response times and targets, and five years of fixes after each release from its first. |
| 2026-12-05 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | FerroBRIDGE keeps its state in a PostgreSQL state store every replica shares, which is what to back up with the CDR and remove at decommissioning; FerroEHR's national-identifier key and scanner, which FerroEHR removed, are gone from its settings and maintenance; the links to the FerroEHR and FerroBRIDGE books follow their moved sections. |
| 2026-12-05 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | The links to the FerroEHR book follow its moved sections. |
| 2026-12-05 | [Annex III 1: a detailed description of the EHR system](ehds/annex-iii-1-description.md) | The links to the FerroEHR book follow its moved sections. |
| 2026-12-05 | [The EHDS EHR system: readiness](ehds/readiness.md) | The links to the FerroEHR book follow its moved sections. |
| 2026-12-05 | [The EHDS EHR system: technical documentation](ehds/technical-documentation.md) | The links to the FerroEHR book follow its moved sections. |
| 2026-12-05 | [How the products fit together](architecture.md) | FerroSYS's row names its performance gate and its post-quantum OpenPGP signatures. |
| 2026-12-05 | [FerroHEALTH documentation](index.md) | FerroSYS's row names its performance gate and its post-quantum OpenPGP signatures. |
| 2026-11-28 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | FerroEHR settings name only keys FerroEHR reads: the legal basis is `[audit.regulatory.legal_basis]` with `lawfulness` and `condition`, and an emergency is an emergency justification of the `ACCESS_POLICY` (`justifications` with `emergency: true`), which replaced `[audit] emergency_purpose_codes` and `[authz.rbac] emergency_access_role` (FerroEHR#6587). |
| 2026-11-26 | [How the products fit together](architecture.md) | FerroSMART is released and drawn solid; every console is server-rendered; FerroAUDIT, FerroUI and FerroSYS name every product that uses them. |
| 2026-11-26 | [FerroHEALTH documentation](index.md) | FerroSMART joins the products, which are six, and FerroTASK is the one planned product. |
| 2026-11-26 | [Licensing and trademarks](licensing.md) | FerroSMART's licensing page is linked. |
| 2026-11-26 | [Security](security.md) | FerroSMART and FerroPIX attach a vulnerability record to each release. |
| 2026-11-17 | [How the products fit together](architecture.md) | FerroSMART, the SMART App Launch 2.x authorization server, is a product again, being built: it issues the access tokens, and every product checks them through its `ferrohealth-smart`. The repository is FerroSMART, renamed from FerroAUTH, and the shared libraries are FerroAUDIT, FerroUI and FerroSYS. |
| 2026-11-17 | [FerroHEALTH documentation](index.md) | FerroSMART joins the products on the way, with its book at ferrosmart.eu, and the shared libraries are three. |
| 2026-11-17 | [Licensing and trademarks](licensing.md) | FerroSMART is a product again, renamed from FerroAUTH. |
| 2026-11-17 | [Security](security.md) | FerroAUTH is FerroSMART again; its row names the image it will publish. |
| 2026-11-17 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | The person's rule lives in FerroSMART's `ferrohealth-smart`, the repository renamed from FerroAUTH. |
| 2026-11-16 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | FerroEHR settings name only keys FerroEHR reads: `[deployment] profile` and `accepts`, `[audit.syslog] url` and `[audit.store] verify_interval`. The access log has no fail mode and its local store no switch. Its retention is `ACCESS_POLICY.log_retention` and its category map the audit category register, both in the CDR. The natural person comes from the party binding, and who may do what is a policy grant under `[authz.grants] allowed`. |
| 2026-11-09 | [Security](security.md) | A vulnerability report by email goes to security@cadasto.com, the manufacturer's address for vulnerability reports, in place of info@cadasto.com. |
| 2026-11-09 | [Post-market](post-market.md) | A vulnerability report by email goes to security@cadasto.com; incidents, complaints and requests from an authority stay at info@cadasto.com. |
| 2026-11-09 | [The EHDS EHR system: information sheet](ehds/information-sheet.md) | Vulnerability reports go to security@cadasto.com; the single point of contact stays info@cadasto.com. |
| 2026-11-09 | [The Cyber Resilience Act](cra.md) | The single point of contact for vulnerability reports is security@cadasto.com. |
| 2026-11-03 | [Annex III 6: a copy of the EU declaration of conformity](ehds/annex-iii-6-declaration-of-conformity.md) | The draft names the logging component in both products: FerroEHR records the accesses to its own API, and FerroBRIDGE, from the first release that carries FerroBRIDGE#1377 and with its `[audit]` section enabled, records each access to its FHIR facade through `ehds-logging` and sends it as an IHE BALP `AuditEvent` through `ihe-atna`, failing closed. The declaration names the `ehds-logging` version of each product. |
| 2026-11-03 | [The EHDS EHR system: readiness](ehds/readiness.md) | The logging component and Annex II 3.2: FerroEHR's record of an access through FerroBRIDGE's FHIR facade names the bridge's credential, and FerroBRIDGE records each access to its FHIR facade from the first release that carries FerroBRIDGE#1377, naming the natural person, failing closed. The EHR system decision names FerroBRIDGE#1301 and FerroBRIDGE#1377, and says how the two components stay independent. |
| 2026-11-03 | [The EHDS EHR system: information sheet](ehds/information-sheet.md) | (b) and (e): FerroBRIDGE records each access to its FHIR facade from the first release that carries FerroBRIDGE#1377, over IHE ITI-20 as a BALP `AuditEvent`. |
| 2026-11-03 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | FerroBRIDGE settings: turn on `[audit]` so the bridge records each access to its FHIR face, size its spool, and know that a full spool refuses the access. FerroEHR's access log is the log of its own API. |
| 2026-11-03 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | Chapter III: FerroBRIDGE records each access to its FHIR facade from the first release that carries FerroBRIDGE#1377; the deployer turns on its `[audit]` section and runs the Audit Record Repository. |
| 2026-11-03 | [Annex III 1: a detailed description of the EHR system](ehds/annex-iii-1-description.md) | FerroBRIDGE documents the recording of its FHIR facade's accesses with its own releases. |
| 2026-11-03 | [Annex III 4: verification and validation results](ehds/annex-iii-4-verification-and-validation.md) | The tests of FerroBRIDGE's recording of its FHIR facade's accesses are named. |
| 2026-11-03 | [How the products fit together](architecture.md) | FerroAUDIT: FerroBRIDGE records each access to its FHIR facade from the first release that carries FerroBRIDGE#1377. |
| 2026-11-01 | [The EHDS EHR system: technical documentation](ehds/technical-documentation.md) | The test evidence names FerroEHR's conformance record as it stands: the released Veredictum profile's `results.json` and `summary.md`, the BASE and OPTIONS result and the README badges, with no tier and no certificate. |
| 2026-11-01 | [Annex III 4: verification and validation results](ehds/annex-iii-4-verification-and-validation.md) | The openEHR evidence names FerroEHR's conformance record as it stands: the released Veredictum profile's `results.json` and `summary.md`, the BASE and OPTIONS result and the README badges, with no tier and no certificate. |
| 2026-10-31 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | Chapter II right by right: the Art. 3(3) delayed access and the Art. 5 rules for what a person inserts are FerroEHR's, merged in FerroEHR#4509 and FerroEHR#4510; the Art. 9 row says a held record stays out of the person's own trail until release; the Art. 10 opt-out is planned in FerroEHR#4516, and the Art. 8 restriction is no longer offered as it. FerroEHR's configuration read is `GET {ext}/admin/config`, outside the openEHR base path. |
| 2026-10-31 | [The EHDS EHR system: readiness](ehds/readiness.md) | Annex II 1.3 names the Art. 3(3) and Art. 5 parts as FerroEHR's, and the Art. 10 opt-out as the one part not provided yet. |
| 2026-10-29 | [The EHDS EHR system: readiness](ehds/readiness.md) | Annex II 1.4 records the run of 2026-10-29 against independent ATNA implementations, with no disagreement, and the two fixes it rests on, which ship in FerroEHR's next release. |
| 2026-10-28 | [The EHDS EHR system: readiness](ehds/readiness.md) | Annex II 1.1 cites the logging component's stated performance and its release measurement; 1.2 says the chart has no default posture and why the `hostUsers: false` run is still open; 1.4 records the first run against independent ATNA implementations and the defects it found; 3.4 keys retention and access rights on the origin and the category. |
| 2026-10-28 | [Annex III 6: a copy of the EU declaration of conformity](ehds/annex-iii-6-declaration-of-conformity.md) | A draft of the one declaration for both acts, point by point against EHDS Annex IV and CRA Annex V: the identification and the manufacturer filled, every statement only an assessment and a signature can make marked not made. Not a declaration, attached to no release. |
| 2026-10-28 | [The EHDS EHR system: technical documentation](ehds/technical-documentation.md) | Annex III point 6 notes the draft. |
| 2026-10-28 | [The EHDS EHR system: readiness](ehds/readiness.md) | Annex II 1.3 names, right by right, what FerroEHR provides for Chapter II and the two parts it does not provide yet, each with its FerroEHR issue. |
| 2026-10-28 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | Chapter II right by right: for each right, the part the EHR system must provide, what FerroEHR provides, and what stays with the deployer or the Member State (Annex II 1.3). The Art. 8 row says the restriction of access is shipped. |
| 2026-10-28 | [The EHDS EHR system: readiness](ehds/readiness.md) | Annex II 3.2: FerroEHR ships a category map that applies until a deployment declares its own, the production profile refuses to start while no map applies, and the instructions for use say how to declare the natural person behind a token. |
| 2026-10-28 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | The access log: FerroEHR's shipped category map, and how to declare the natural person behind a token in `[authz.professional]` (Annex II 3.2(b)). |
| 2026-10-28 | [The EHDS EHR system: readiness](ehds/readiness.md) | The interoperability component is FerroBRIDGE's published `eehrxf` crate; its row and Annex II 2.1 to 2.3 link FerroBRIDGE's pages for the component and for receiving a document. |
| 2026-10-28 | [How the products fit together](architecture.md) | FerroSYS no longer reads as unreleased: every crate is published, the FerroSYS releases page names the current versions, and the products that use it are named. |
| 2026-10-28 | [FerroHEALTH documentation](index.md) | FerroSYS's row says its crates are published and links the FerroSYS releases page. |
| 2026-10-26 | [The EHDS EHR system: readiness](ehds/readiness.md) | FerroEHR ships the whole logging component; the planned move of the access log to a FerroSYS service, which is not planned, is gone. |
| 2026-10-26 | [Annex III 1: a detailed description of the EHR system](ehds/annex-iii-1-description.md) | FerroSYS is no longer named as a planned third product of the EHR system. |
| 2026-10-26 | [Annex III 6: a copy of the EU declaration of conformity](ehds/annex-iii-6-declaration-of-conformity.md) | FerroSYS is no longer named as a planned third product of the EHR system. |
| 2026-10-26 | [Revisions](revisions.md) | The EHDS system documents joined the book. |
| 2026-10-26 | [FerroHEALTH documentation](index.md) | The EHDS system's information sheet, instructions for use, readiness record and technical documentation are listed. |
| 2026-10-26 | [The EHDS EHR system: information sheet](ehds/information-sheet.md) | First revision: the system's information sheet (EHDS Art. 38), moved from FerroEHR's book and written for both products. The version of the system is the release of the product a copy accompanies, with the oldest release of the other product it is tested against, and each release appends its own versions. |
| 2026-10-26 | [The EHDS EHR system: instructions for use](ehds/instructions-for-use.md) | First revision: the system's instructions for use (EHDS Art. 30(1)(d)), moved from FerroEHR's book, with FerroBRIDGE's part beside FerroEHR's. |
| 2026-10-26 | [The EHDS EHR system: readiness](ehds/readiness.md) | First revision: the readiness record, moved from FerroEHR's book and rendered from `website/book/ehds.yaml`, with every issue named by its repository. |
| 2026-10-26 | [The EHDS EHR system: technical documentation](ehds/technical-documentation.md) | First revision: the Annex III index, moved from FerroEHR's book and rendered from `website/book/ehds.yaml`. |
| 2026-10-26 | [Annex III 1: a detailed description of the EHR system](ehds/annex-iii-1-description.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-1-description.md`. |
| 2026-10-26 | [Annex III 2: the system in place to evaluate performance](ehds/annex-iii-2-performance-evaluation.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-2-performance-evaluation.md`. |
| 2026-10-26 | [Annex III 3: the common specifications used](ehds/annex-iii-3-common-specifications.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-3-common-specifications.md`. |
| 2026-10-26 | [Annex III 4: verification and validation results](ehds/annex-iii-4-verification-and-validation.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-4-verification-and-validation.md`. |
| 2026-10-26 | [Annex III 5: a copy of the information sheet](ehds/annex-iii-5-information-sheet.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-5-information-sheet.md`. |
| 2026-10-26 | [Annex III 6: a copy of the EU declaration of conformity](ehds/annex-iii-6-declaration-of-conformity.md) | First revision, from FerroEHR's `docs/technical-documentation/annex-iii-6-declaration-of-conformity.md`. |
| 2026-10-26 | [How the products fit together](architecture.md) | The family end-to-end lane: what it runs and asserts, how to run it on your own machine, and how its image pins follow each release. |
| 2026-10-26 | [How the products fit together](architecture.md) | FerroTASK is restored as the planned product, in the diagram and in the text; FerroPIX is drawn solid as a released, running server; FerroFORMS is greyed out because it is paused. |
| 2026-10-26 | [FerroHEALTH documentation](index.md) | FerroTASK is restored as the planned product; FerroPIX's row no longer says its server is being built. |
| 2026-10-26 | [Licensing and trademarks](licensing.md) | FerroTASK's licence row is restored. |
| 2026-10-26 | [How the products fit together](architecture.md) | FerroSYS is a set of shared crates beside FerroAUTH, FerroAUDIT and FerroUI, never a control plane; it leaves the products and the diagram's instance for the library band. FerroTASK, in no family plan, leaves the page and the diagram. |
| 2026-10-26 | [FerroHEALTH documentation](index.md) | No planned products: FerroSYS joins the shared libraries, and FerroTASK, in no family plan, is no longer listed. |
| 2026-10-26 | [Licensing and trademarks](licensing.md) | FerroSYS's licence is listed with the shared libraries, with the use its Additional Use Grant names; FerroTASK's row is gone and its name stays in the brand terms. |
| 2026-10-25 | [How the products fit together](architecture.md) | The family as five products, each in its own lane, with the protocol each speaks; FerroBRIDGE takes clinical HL7 Version 2 messages in over MLLP; FerroFED asks FerroPIX who a patient is; FerroEHR no longer feeds FerroPIX and is to look a subject up there as a client; the protocol clients and models stay with the product that owns them; every console is reactive; FerroFORMS is paused; FerroSMART is renamed FerroAUTH and holds `ferrohealth-authz` beside `ferrohealth-smart`. |
| 2026-10-25 | [FerroHEALTH documentation](index.md) | The five products and what each owns; FerroFORMS is paused; FerroSMART is renamed FerroAUTH, which holds authentication and the policy decision; every console is reactive. |
| 2026-10-25 | [Licensing and trademarks](licensing.md) | FerroSMART is renamed FerroAUTH. |
| 2026-10-25 | [Security](security.md) | FerroSMART is renamed FerroAUTH. |
| 2026-10-24 | [Security](security.md) | The family's fix-time targets by severity, counted from the confirmed assessment, and the acknowledgement and assessment times in the family wording; the per-product table gains a fix-time column, and the FerroEHR, FerroFED, FerroPIX, FerroAUDIT and FerroSMART rows state the family times. |
| 2026-10-24 | [FerroHEALTH documentation](index.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [How the products fit together](architecture.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [The Cyber Resilience Act](cra.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [Licensing and trademarks](licensing.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [The manufacturer](manufacturer.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [Post-market](post-market.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [Security](security.md) | FerroCHART is renamed FerroFORMS, at ferroforms.eu. |
| 2026-10-24 | [The Cyber Resilience Act](cra.md) | FerroTERM is a default product whose conformity is assessed by internal control (module A), the owner's decision of 2026-10-24, and its row links its CRA user information and risk assessment. |
| 2026-10-23 | [The Cyber Resilience Act](cra.md) | FerroBRIDGE, FerroFED and FerroTERM's CRA information and instructions to the user are linked beside FerroEHR's, and FerroBRIDGE's row names its page. |
| 2026-10-23 | [Security](security.md) | FerroAUDIT, FerroSMART and FerroUI join the per-product table, and the FerroFED, FerroTERM, FerroBRIDGE and FerroPIX rows are current; the release checks every product shares, and each product's VEX documents and image scans; VEX is no longer described as FerroEHR's alone. |
| 2026-10-22 | [Licensing and trademarks](licensing.md) | Each released product's licensing page is linked beside its `LICENSE`, FerroPIX's on `ferropix.eu` included. |
| 2026-10-22 | [FerroHEALTH documentation](index.md) | FerroPIX's book is linked, and FerroUI is the one source for every console's user interface, with its console guide linked. |
| 2026-10-22 | [How the products fit together](architecture.md) | FerroFED and FerroPIX use FerroSMART, FerroEHR and FerroFED use FerroAUDIT, and FerroUI leads every console's user interface. |
| 2026-10-20 | [FerroHEALTH documentation](index.md) | FerroPIX has released and joins the products; the shared libraries FerroSMART, FerroAUDIT and FerroUI are named, and none of them is a product. |
| 2026-10-20 | [How the products fit together](architecture.md) | The shared libraries and who uses each; FerroEHR resolves and feeds FerroPIX, whose pseudonym its EHR_STATUS carries; FerroPIX owns the IHE identity crates; the diagram draws the libraries as a band outside the instance. |
| 2026-10-20 | [Licensing and trademarks](licensing.md) | The shared libraries' licences, their hosted-service definitions and their names; FerroPIX's hosted-service definition. |
| 2026-10-20 | [Security](security.md) | FerroPIX and the shared libraries' reporting routes, and FerroPIX's support statement. |
| 2026-10-19 | [Security](security.md) | Only the newest release of a product is supported; the five years of Art. 13(8) are a commitment to keep publishing fixes in new releases. |
| 2026-10-19 | [The Cyber Resilience Act](cra.md) | The support period is a commitment to keep publishing fixes in new releases, and only the newest release is supported. |
| 2026-10-19 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | The deploying organisation runs the newest release, the only one supported. |
| 2026-10-19 | [FerroHEALTH documentation](index.md) | The planned authorisation service is withdrawn. |
| 2026-10-19 | [Licensing and trademarks](licensing.md) | The withdrawn authorisation service left the licence table and the brand names. |
| 2026-10-19 | [How the products fit together](architecture.md) | The withdrawn authorisation service left the diagram; each product authorises its own callers against the deployment's authorization server. |
| 2026-10-08 | [FerroHEALTH documentation](index.md) | First revision. |
| 2026-10-08 | [The manufacturer](manufacturer.md) | First revision, from FerroEHR's manufacturer record and compliance pages. |
| 2026-10-08 | [Security](security.md) | First revision: the shared parts of FerroEHR's `SECURITY.md`, with the points where the products' own policies differ. |
| 2026-10-08 | [Post-market](post-market.md) | First revision, from FerroEHR's post-market page and procedure; the registers stay per product. |
| 2026-10-08 | [The Cyber Resilience Act](cra.md) | First revision: the manufacturer's side of FerroEHR's CRA page, with the conformity route of each product. |
| 2026-10-08 | [The EHDS EHR system: intended purpose](ehds/intended-purpose.md) | First revision: the system-level statement for FerroEHR and FerroBRIDGE, taking over those parts of FerroEHR's statement version 1 of 2026-10-06. |
| 2026-10-08 | [The EHDS EHR system: shared responsibility](ehds/shared-responsibility.md) | First revision, from FerroEHR's shared-responsibility page. |
| 2026-10-08 | [Licensing and trademarks](licensing.md) | First revision, from FerroEHR's licensing page, each product's `LICENSE` and `CONTRIBUTING.md`, and `TRADEMARKS.md`. |
| 2026-10-08 | [How the products fit together](architecture.md) | First revision, around the family architecture diagram. |
| 2026-10-08 | [Revisions](revisions.md) | First revision. |
