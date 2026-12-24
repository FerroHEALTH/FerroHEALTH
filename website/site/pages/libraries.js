// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { facts, opening, section, text } from '@ferrohealth/site';

import { GH } from '../products.js';

const all = 'All seven products.';

export default ({ figures }) => ({
  title: 'The shared libraries of FerroHEALTH',
  description:
    'FerroAUDIT, FerroUI and FerroSYS, which the products are built with, and the Rust crates each product publishes for others.',
  main: [
    opening({
      title: 'What the products share',
      lead: 'Three libraries hold what every product would otherwise write for itself. They are built into the products and never run on their own.',
    }),
    section({
      title: 'FerroAUDIT<br>The audit log',
      id: 'ferroaudit',
      body: facts([
        [
          'Holds',
          'The whole IHE ATNA and BALP audit trail: sending, a store that forwards later, and reading back. And the record of each access that the European Health Data Space asks for.',
        ],
        ['Used by', 'FerroEHR, FerroBRIDGE, FerroFED, FerroPIX, FerroSMART and FerroTASK.'],
        ['Crates', '<code>ihe-atna</code> and <code>ehds-logging</code>.'],
        ['Release', `${figures.release('FerroAUDIT').version}.`, [['GitHub', `${GH}/FerroAUDIT`]]],
      ]),
    }),
    section({
      title: 'FerroUI<br>The screens',
      id: 'ferroui',
      body: facts([
        [
          'Holds',
          'The components, the styles and the design of every console, with a theme per product, light and dark. And the parts these public sites are built with.',
        ],
        ['Quick', 'Each page is drawn by its server, so it shows before its scripts load.'],
        ['Readable', 'Every pair of colours is tested against level AA of WCAG.'],
        ['Used by', all],
        [
          'Release',
          `${figures.release('FerroUI').version}.`,
          [
            ['GitHub', `${GH}/FerroUI`],
            ['how a console is drawn', `${GH}/FerroUI/blob/main/docs/rendering-model.md`],
          ],
        ],
      ]),
    }),
    section({
      title: 'FerroSYS<br>The plumbing',
      id: 'ferrosys',
      body: facts([
        [
          'Holds',
          'Secrets, configuration, logging and OpenTelemetry, health checks, the web server and its orderly stop, the usage report, the speed test, and signatures made for quantum computers.',
        ],
        ['Is not', 'A central service. It is a set of crates, each with its own version.'],
        ['Used by', all],
        [
          'Crates',
          '<code>ferrohealth-*</code>, listed in its README.',
          [
            ['GitHub', `${GH}/FerroSYS`],
            ['releases', `${GH}/FerroSYS/releases`],
          ],
        ],
      ]),
    }),
    section({
      title: 'Published by the products',
      id: 'crates',
      body:
        text(
          'What belongs to one standard stays with the product that owns it. Any Rust project can use these from crates.io.',
        ) +
        facts([
          [
            'FerroEHR',
            '<code>openehr-*</code>: the openEHR models and a client for the REST API.',
            [['Crates', 'https://ferroehr.eu/docs/latest/crates.html']],
          ],
          [
            'FerroBRIDGE',
            '<code>fhir-types</code>, the HL7 FHIR model, <code>ferrobridge-term</code>, a terminology client, <code>fhirconnect</code>, and <code>eehrxf</code>, the European exchange format.',
            [['Crates', 'https://ferrobridge.eu/docs/operate/versions-and-releases.html']],
          ],
          [
            'FerroPIX',
            '<code>ihe-iti</code>, the IHE identity profiles, and <code>nl-generic-functions</code>, the Dutch Generic Functions.',
            [['Crates', 'https://ferropix.eu/docs/crates/index.html']],
          ],
          [
            'FerroSMART',
            '<code>ferrohealth-smart</code>, <code>ferrohealth-authz</code> and <code>ferrohealth-session</code>: checking access, the rules, and a console’s sign-in.',
            [['Crates', 'https://ferrosmart.eu/docs/explanation/shared-crates.html']],
          ],
        ]),
    }),
  ].join('\n'),
});
