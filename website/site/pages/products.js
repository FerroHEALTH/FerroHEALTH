// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { code, day, facts, lines, note, opening, section, table, text } from '@ferrohealth/site';

import { drawings } from '../drawings.js';
import { GH, mark, products } from '../products.js';

const forms = { name: 'FerroFORMS', line: 'Builds entry forms, paused' };

export default ({ figures }) => {
  const part = ({ name, text: words, site, facts: rows }) => {
    const { version, published } = figures.release(name);
    return `<section id="${name.toLowerCase()}" class="wrap"><div class="section product">
<div class="about">
${mark(name)}
<h2>${name}</h2>
${text(words)}
<a class="site" href="${site}">${site.startsWith(GH) ? `${name} on GitHub` : new URL(site).host}</a>
${note(`Latest release ${version}, <span class="whole">${day(published)}</span>.`)}
</div>
<div class="body">${drawings[name]}
${lines(rows)}</div>
</div></section>`;
  };
  const release = ({ name, line }) => {
    const { version, published, pushed } = figures.release(name);
    return [
      `${name}<br><span class="light">${line}</span>`,
      `<a href="${GH}/${name}/releases">${version}</a>`,
      published,
      pushed,
    ];
  };
  return {
    title: 'The seven products of FerroHEALTH',
    description:
      'What each of the seven servers does, speaks, stores and publishes, which standards they follow, how to run several together, and their latest releases.',
    main: [
      opening({ title: 'Seven servers, each with one job', lead: 'Each has its own releases and documentation.' }),
      ...products.map(part),
      section({
        title: 'FerroFORMS, paused',
        id: 'ferroforms',
        body:
          text(
            `Builds an entry form from an openEHR template, shows it to a clinician and turns what they type back into a record entry. Its development is paused, and release ${figures.release('FerroFORMS').version} stays available.`,
          ) +
          lines([
            [
              'Works with',
              'An openEHR server, over the openEHR REST API. The layout is kept apart from the template, so a new version of the template does not undo it.',
            ],
            [
              'Find it at',
              `<a href="https://ferroforms.eu/">ferroforms.eu</a>, <a href="https://ferroforms.eu/docs/">its documentation</a> and <a href="${GH}/FerroFORMS">GitHub</a>.`,
            ],
          ]),
      }),
      section({
        title: 'What holds for every product',
        id: 'principles',
        body: facts([
          [
            'The standard is the interface',
            'openEHR for the record, HL7 FHIR for exchange and codes, OMOP for research. Where a standard publishes a model that a machine can read, the code is generated from it.',
          ],
          [
            'One edition',
            'Everything is in one public repository per product. No function is kept back for a paid edition.',
            [['Licence', '/licence/']],
          ],
          [
            'Measured',
            'The results on these sites are filled in from records in the repositories, and a check fails when a page and its record differ.',
          ],
          ['One program to run', 'Each server is a single program in a small image, for one organisation.'],
        ]),
      }),
      section({
        title: 'What they speak',
        id: 'standards',
        body:
          facts([
            [
              'Records',
              'openEHR REST API, AQL, the Reference Model, archetypes and operational templates. PostgreSQL for storage.',
            ],
            ['Codes', 'HL7 FHIR terminology, SNOMED CT, LOINC, ICD-10, ICD-11, RxNorm and UCUM.'],
            [
              'Exchange and research',
              'HL7 FHIR, HL7 Version 2 over MLLP, FHIRconnect, OMOCL, OMOP, IHE PIX, PDQ and PMIR, AMQP and S3.',
            ],
            [
              'Running it',
              'OpenID Connect, SMART App Launch, IHE ATNA and BALP for the audit log, OpenTelemetry, Prometheus, Kubernetes and Helm.',
            ],
          ]) + note('Which version of each standard a product follows is on its own site.'),
      }),
      section({
        title: 'Run several together',
        id: 'quick-start',
        body:
          text(
            'No product needs another to start. FerroFORMS’s release has one file that starts three of them: FerroFORMS, FerroEHR with its database, and FerroTERM.',
          ) +
          code(`curl -LO ${GH}/FerroFORMS/releases/latest/download/compose.yaml
FERROCHART_CDR_URL=http://ferroehr:8080/ferroehr/rest/openehr \\
FERROCHART_TERM_URL=http://ferroterm:8080/r4 \\
docker compose --profile demo up`) +
          note(
            'Then open localhost:8080. The <a href="/docs/architecture.html#running-them-side-by-side">documentation</a> says how to connect the others, and shows <a href="/docs/architecture.html#the-family-end-to-end-lane">the test that runs them together every week</a>.',
          ),
      }),
      section({
        title: 'Releases',
        id: 'releases',
        body:
          table({
            label: 'Releases',
            head: ['Product', 'Latest release', 'Published', 'Last change'],
            rows: [...products, forms].map(release),
          }) + note('Read from GitHub when the site is built, several times a day.'),
      }),
    ].join('\n'),
  };
};
