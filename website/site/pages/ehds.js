// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { facts, figures as list, heading, link, note, opening, pair, say, section, text } from '@ferrohealth/site';

import { measured, unmet } from '../measures.js';

const more = (...links) => note(links.map(link).join(' · '));

export default async ({ record }) => {
  const file = await record('figures.json');
  const of = (...groups) => list(groups.flatMap((group) => measured(file, group)));
  const { missing, all } = unmet(file);
  return {
    title: 'FerroHEALTH and the European Health Data Space',
    description:
      'What each product has built for Regulation (EU) 2025/327, against which article, what is still missing, and when the law applies. Self-tested and self-assessed.',
    main: [
      opening({
        title: 'European Health Data Space',
        lead: 'Regulation (EU) 2025/327 sets how systems for health records exchange data across Europe, log who looked, and show that log to the patient.',
      }),
      section({
        title: 'In short',
        body: say(
          'No record system can claim to conform yet, ours included: the technical rules are still drafts. We build and test against those drafts.',
        ),
      }),
      section({
        title: 'What there is and what is missing',
        body: pair([
          {
            title: 'Built',
            items: [
              'The six document types of the draft exchange format',
              'A log of every access, which patients can read themselves',
              'Sign-in with a European identity wallet',
              'Answers to a national contact point',
            ],
          },
          {
            title: 'Missing',
            items: [
              'CE marking and the EU declaration of conformity',
              'A run through the European testing environment',
              `${missing} of the ${all} MyHealth@EU requirements are not fully met, listed under FerroFED`,
              'An imaging report that passes the MyHealth@EU guide, and a laboratory report from FerroFED that does',
            ],
          },
        ]),
      }),
      section({
        title: 'When it applies',
        body: facts([
          ['26 March 2027', 'The Regulation applies.'],
          [
            '26 March 2029',
            'Articles 25, 26 and 27 apply to patient summaries, prescriptions and dispensations, and to the systems meant for them.',
          ],
          [
            '26 March 2031',
            'They apply to medical images, test results and discharge reports, and to the systems for those. The rules for record systems then also reach systems an organisation builds or hosts for its own use.',
          ],
        ]),
      }),
      section({
        title: 'How to read the results',
        id: 'results',
        body:
          text(
            'They are our own tests and our own judgement. The patients and documents in them are made up, or are published examples, and a figure of one document says no more than that document. No product has been through the European testing environment, and none has a declaration of conformity or a CE marking. The page describes the code as it is today, which can be ahead of a product’s latest release. Each figure is read from the product when this page is built and links to its record.',
          ) +
          note(
            'Articles 15, 25 and 36 wait for European rules that are still drafts. Article 40 is the testing environment, 39 the declaration, 41 the CE marking.',
          ),
      }),
      section({
        title: 'FerroBRIDGE<br>The European exchange format, Article 25',
        id: 'ferrobridge',
        body:
          text(
            'Its <code>eehrxf</code> library is the part of a record system that the law calls the interoperability component. It turns openEHR records into the draft European format, for each of the six kinds of data, and is tested against the MyHealth@EU profiles.',
          ) +
          of('format', 'profiles') +
          note(
            '“Held” means that our documents carry the element where the draft requires it, and not more often than it allows. An element of the draft that has no place in the European profiles is counted apart, <a href="https://github.com/FerroHEALTH/FerroBRIDGE/blob/main/conformance/README.md">in the full list</a>. “Resolved” means that a decision is recorded for it. No imaging report can pass its MyHealth@EU guide today, because the guide splits one extension twice.',
          ) +
          more(
            ['The component', 'https://ferrobridge.eu/docs/evaluate/interoperability-component.html'],
            ['which profiles', 'https://ferrobridge.eu/docs/evaluate/ehds-readiness.html'],
          ),
      }),
      section({
        title: 'FerroEHR<br>The access log, Annex II 3',
        id: 'ferroehr',
        body:
          text(
            'Records every access in a chained store, with FerroAUDIT, the family’s audit library. A patient reads who looked at their record, when and why. You set the rules: with a care relationship required, a clinician outside it gets in only for a purpose you allow and with a reason, which the patient sees (Article 11(5)). A restriction the patient has set (Article 8) still holds then, unless you allow it to be opened in an emergency. A restriction of processing (GDPR Article 18) refuses everybody, also in an emergency.',
          ) +
          of('FerroEHR', 'FerroAUDIT') +
          more(
            ['What the log holds', 'https://ferroehr.eu/docs/dev/ehds-logging.html'],
            ['how a patient reads it', 'https://ferroehr.eu/docs/dev/audit-integrity.html'],
          ),
      }),
      section({
        title: 'FerroFED<br>Behind a national contact point, Article 23',
        id: 'ferrofed',
        body:
          text(
            'A national contact point asks FerroFED for documents over FHIR. It builds them from FerroEHR and other openEHR servers.',
          ) +
          of('FerroFED') +
          heading('What is still missing') +
          facts([
            [
              'The imaging report',
              'The MyHealth@EU guide refuses every one, because its profile splits one extension twice.',
            ],
            [
              'The laboratory report',
              'Its guide names a profile that a newer build of the core guide has dropped, so none passes both.',
            ],
            ['A person’s own access', 'Partly met. The rest is not judged, for the reason below.'],
            [
              'Security and monitoring',
              'Partly met. What else these requirements ask is not judged, because the catalogue’s text for them is not available to us.',
            ],
            ['Status', 'Our own assessment gives no “Operation Ready” status.'],
          ]) +
          more(['The assessment, requirement by requirement', 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html']),
      }),
      section({
        title: 'FerroPIX<br>Who the patient is',
        id: 'ferropix',
        body:
          text(
            'Links a person’s numbers across organisations, holds every type of number the draft format names, and gives the short patient record a national contact point asks for.',
          ) +
          of('FerroPIX') +
          more(['Test results', 'https://ferropix.eu/docs/evaluate/conformance.html']),
      }),
      section({
        title: 'FerroTERM<br>The codes the format uses',
        id: 'ferroterm',
        body:
          text(
            'Has a loader for each code system the draft format names, and for the value sets of MyHealth@EU. You get each from its publisher, with the licence it needs. Our tests use made-up or freely licensed files, not the releases themselves.',
          ) +
          of('FerroTERM') +
          more(['Loading the code systems', 'https://ferroterm.eu/docs/operate/loading-eehrxf.html']),
      }),
      section({
        title: 'FerroSMART<br>Sign-in with a European identity wallet',
        id: 'ferrosmart',
        body:
          text(
            'A person signs in with the identity in their wallet, and the app gets the access they allow. FerroSMART never asks for the portrait.',
          ) +
          of('FerroSMART') +
          more(
            ['Test results', 'https://ferrosmart.eu/docs/evaluate/conformance.html'],
            ['how the wallet works', 'https://ferrosmart.eu/docs/explanation/eudi-wallet.html'],
          ),
      }),
      section({
        title: 'The record behind this page',
        id: 'record',
        body: facts([
          [
            'Requirement by requirement',
            'What FerroEHR and FerroBRIDGE provide together, and what is open.',
            [['Readiness', '/docs/ehds/readiness.html']],
          ],
          [
            'Intended purpose',
            'What the two are meant for, and what they are not.',
            [['Statement', '/docs/ehds/intended-purpose.html']],
          ],
          [
            'Your part',
            'What the law asks of you, the organisation that runs it.',
            [['Who does what', '/docs/ehds/shared-responsibility.html']],
          ],
        ]),
      }),
    ].join('\n'),
  };
};
