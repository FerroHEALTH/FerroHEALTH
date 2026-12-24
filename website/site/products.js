// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

// What this site says of each product.

export const GH = 'https://github.com/FerroHEALTH';

/** `line` stands on the home page and in the table of releases, `text` beside the drawing. */
export const products = [
  {
    name: 'FerroEHR',
    site: 'https://ferroehr.eu/',
    book: 'https://ferroehr.eu/docs/latest/',
    line: 'Keeps the health record',
    text: 'Stores health records in the openEHR standard and answers questions about them, so the record outlives the application that wrote it. Its viewer is one example of such an application.',
    facts: [
      ['Speaks', 'openEHR REST API and AQL.'],
      ['Keeps', 'Every version, attested and signed where you ask for it.'],
      ['Leaves to others', 'FHIR and OMOP to FerroBRIDGE, other organisations to FerroFED, patient numbers to FerroPIX.'],
      ['Runs on', 'PostgreSQL.'],
      ['Publishes', 'The <code>openehr-*</code> crates: the openEHR models and a client.'],
    ],
  },
  {
    name: 'FerroTERM',
    site: 'https://ferroterm.eu/',
    book: 'https://ferroterm.eu/docs/',
    line: 'Knows what medical codes mean',
    text: 'Tells other systems what a code from SNOMED CT, LOINC or ICD-10 stands for. You bring the code systems you hold a licence for.',
    facts: [
      ['Speaks', 'HL7 FHIR, several versions at once, each at its own address.'],
      [
        'Code systems',
        'SNOMED CT, LOINC, ICD-10, ICD-11, RxNorm, UCUM and any FHIR code system.',
        [['The full list', 'https://ferroterm.eu/docs/evaluate/code-systems.html']],
      ],
      [
        'Runs on',
        'Ordinary hardware, without a database server. A full SNOMED CT edition fits.',
        [['Measured', 'https://ferroterm.eu/benchmarks.html']],
      ],
      [
        'Compared',
        'With other terminology servers, by features, from each project’s own documentation.',
        [['Comparison', 'https://ferroterm.eu/comparison.html']],
      ],
    ],
  },
  {
    name: 'FerroBRIDGE',
    site: 'https://ferrobridge.eu/',
    book: 'https://ferrobridge.eu/docs/',
    line: 'Translates between record formats',
    text: 'Carries records between openEHR and HL7 FHIR, takes in HL7 Version 2 messages with a mapping you write, and fills an OMOP database for research.',
    facts: [
      ['Speaks', 'HL7 FHIR both ways, HL7 Version 2 in, OMOP out, and the openEHR REST API to the record.'],
      ['Translations', 'FHIRconnect for FHIR and OMOCL for OMOP: files that you can read, check and change.'],
      ['Stores', 'No clinical record. It keeps a map of identities and its own state, and the research load writes typed rows into your database.'],
      ['Works with', 'An openEHR server, over the openEHR REST API. Tested with FerroEHR.'],
      [
        'Publishes',
        '<code>fhir-types</code>, <code>ferrobridge-term</code> and <code>eehrxf</code>, the European exchange format.',
      ],
    ],
  },
  {
    name: 'FerroFED',
    site: 'https://ferrofed.eu/',
    book: 'https://ferrofed.eu/docs/',
    line: 'Finds records at other organisations',
    text: 'Asks every connected organisation for its part of a patient’s record and combines the answers. It keeps no copy.',
    facts: [
      ['Speaks', 'openEHR REST API and AQL, and HL7 FHIR.'],
      [
        'Asks',
        'Each server with ordinary AQL, limited to that server’s own record number. FerroPIX first says who the patient is.',
      ],
      ['Answers', 'As one server would, and names where each part came from.'],
      ['For Europe', 'Sits behind a national contact point.', [['EHDS', '/ehds/#ferrofed']]],
    ],
  },
  {
    name: 'FerroPIX',
    site: 'https://ferropix.eu/',
    book: 'https://ferropix.eu/docs/',
    line: 'Knows which patient numbers belong together',
    text: 'Links the patient numbers of different organisations. Where it is not sure, a person compares and decides.',
    facts: [
      ['Speaks', 'IHE PIXm, PDQm, PMIR and XCPD, and HL7 Version 2 (ITI-8, ITI-9, ITI-21 and ITI-10).'],
      ['Protects', 'It can make the pseudonym a record carries, so the record holds no identifying number.'],
      [
        'Publishes',
        '<code>ihe-iti</code>, IHE identity profiles, and <code>nl-generic-functions</code>, Dutch Generic Functions.',
      ],
    ],
  },
  {
    name: 'FerroSMART',
    site: 'https://ferrosmart.eu/',
    book: 'https://ferrosmart.eu/docs/',
    line: 'Decides which app may see what',
    text: 'Lets people use health apps with the sign-in their organisation already has, or with a European identity wallet.',
    facts: [
      ['Speaks', 'SMART App Launch, OAuth and OpenID Connect.'],
      [
        'Sign-in',
        'Behind Keycloak, Microsoft Entra ID, Okta, ZITADEL or another OpenID Connect provider, or a European identity wallet.',
      ],
      ['For', 'FHIR and openEHR servers that check its tokens.'],
      [
        'Publishes',
        '<code>ferrohealth-smart</code>, with which every product checks access, <code>ferrohealth-authz</code>, the rules, and <code>ferrohealth-session</code>, the consoles’ sign-in.',
      ],
    ],
  },
  {
    name: 'FerroTASK',
    // Its domain serves no page yet.
    site: `${GH}/FerroTASK`,
    book: `${GH}/FerroTASK/tree/main/docs`,
    line: 'Knows which care tasks are due, and for whom',
    text: 'Runs a care plan step by step: which tasks are due, who does them, and what the rules advise when a result comes in.',
    facts: [
      ['Speaks', 'openEHR REST API and AQL, and CDS Hooks for advice inside a record system.'],
      [
        'Plans and rules',
        'Written to our own Task Planning and decision support drafts, with rules in the openEHR Expression Language.',
      ],
      ['Stores', 'No clinical record of its own: results go back into the record.'],
      ['Console', 'Overview, running plans, queues and the lists of definitions. Pages to write and approve plans are planned.'],
    ],
  },
];

/** The product's mark on a white tile, which holds it on every ground. */
export const mark = (name, size = '') =>
  `<img class="tile${size}" src="/assets/products/${name.toLowerCase()}-icon.svg" alt="" width="46" height="46">`;
