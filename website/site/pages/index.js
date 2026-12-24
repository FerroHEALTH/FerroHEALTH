// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { doors, opening, say, section, text } from '@ferrohealth/site';

import { GH, mark, products } from '../products.js';

const week = [
  ['General practice', 'Monday', 'Blood pressure 152/94'],
  ['Laboratory', 'Wednesday', 'Kidney function normal'],
  ['Hospital', 'Friday', 'New medicine started'],
  ['Pharmacy', 'Friday', 'Medicine handed out'],
];
const down = '<svg width="18" height="46" viewBox="0 0 18 46" aria-hidden="true"><path d="M9 2v40M2 34l7 8 7-8"/></svg>';
const journey = `<figure class="week" role="img" aria-label="One week of one patient. On Monday the general practice measures a blood pressure of 152 over 94, on Wednesday the laboratory finds a normal kidney function, on Friday the hospital starts a medicine and the pharmacy hands it out. All four are entries in one record.">
${week
  .map(
    ([place, day, entry]) =>
      `<div><p class="place">${place}</p>${down}<div class="entry"><p>${day}</p><p class="main">${entry}</p></div></div>`,
  )
  .join('\n')}
</figure>
<p class="week-says">One patient, one record.</p>`;

// The map: boxes at fixed places, and the arrows between them, once for a wide and once for a narrow page.
const head = (x, y, turn) => `<path class="head" d="M0 0l-5-9h10z" transform="translate(${x} ${y})${turn ? ` rotate(${turn})` : ''}"/>`;
const downTo = (x, from, to, both) => `<path d="M${x} ${from}V${to}"/>${head(x, to)}${both ? head(x, from, 180) : ''}`;
const rightTo = (y, from, to) => `<path d="M${from} ${y}H${to}"/>${head(to, y, -90)}`;
const wires = (kind, width, height, paths) =>
  `<svg class="wires ${kind}" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" aria-hidden="true">${paths.join('')}</svg>`;
const place = (where, title, more) => `<div class="out ${where}"><b>${title}</b><span>${more}</span></div>`;
const server = (where, name, does) =>
  `<div class="server ${where} is-${name.toLowerCase()}">${mark(name, ' small')}<span><b>${name}</b><br>${does}</span></div>`;
const map = `<figure class="map" role="img" aria-label="Apps use FerroTASK, FerroEHR and FerroFED. FerroTASK, FerroFED and FerroBRIDGE read and write in FerroEHR, which keeps the health record. FerroFED and other organisations ask each other for records, and FerroFED reads documents from FerroBRIDGE. FerroBRIDGE exchanges data with systems that use HL7 FHIR, HL7 Version 2 and OMOP.">
${wires('broad', 1200, 318, [
  downTo(170, 66, 106),
  downTo(385, 66, 230),
  downTo(480, 66, 106),
  downTo(680, 67, 106, true),
  downTo(1030, 67, 106, true),
  rightTo(149, 770, 858),
  downTo(170, 190, 230),
  downTo(600, 190, 230),
  downTo(1030, 190, 230),
])}
${wires('narrow', 350, 322, [
  downTo(54, 58, 94),
  downTo(114, 58, 234),
  downTo(134, 58, 94),
  downTo(200, 59, 94, true),
  downTo(303, 59, 94, true),
  rightTo(145, 229, 241),
  downTo(54, 194, 234),
  downTo(175, 194, 234),
  downTo(296, 194, 234),
])}
${place('apps', 'Apps', 'of hospital and patient')}
${place('others', 'Other organisations', 'and their records')}
${place('formats', 'Systems with other formats', 'FHIR, HL7 Version 2, OMOP')}
${server('task', 'FerroTASK', 'follows the care plan')}
${server('fed', 'FerroFED', 'finds records elsewhere')}
${server('bridge', 'FerroBRIDGE', 'translates')}
${server('ehr', 'FerroEHR', 'keeps the health record')}
</figure>`;

const asked = [
  ['FerroPIX', 'Who is this patient?', 'Asked by FerroEHR, FerroBRIDGE, FerroFED and FerroSMART.'],
  ['FerroTERM', 'What does this code mean?', 'Asked by FerroEHR, FerroBRIDGE, FerroFED, FerroPIX and FerroTASK.'],
  ['FerroSMART', 'Who may see this?', 'The other six check the access it gives.'],
];
const services = `<div class="services">
<h3>Three services the others ask, and your apps can too</h3>
<div>${asked
  .map(
    ([name, question, by]) =>
      `<div class="box sheet own is-${name.toLowerCase()}"><p class="service">${mark(name, ' small')}${name}</p><p class="question">${question}</p><p class="by">${by}</p></div>`,
  )
  .join('\n')}</div>
</div>`;

const list = `<ul class="products">${products
  .map(({ name, line }) => `<li><a href="/products/#${name.toLowerCase()}">${mark(name)}${name}</a><span>${line}</span></li>`)
  .join('\n')}</ul>`;

// The addresses other sites link to are ids here, each at the words that now lead to its subject.
const stands = [
  ['ehds', '/ehds/', 'European Health Data Space', 'what is built, what is missing and when the law applies.'],
  [
    'licensing',
    '/licence/',
    'Licence',
    'free to test, and free for non-commercial use. A hospital that runs it for its patients, or a company in its business, needs a commercial licence.',
  ],
  ['security', '/security/', 'Security', 'how to report a problem and how a fix reaches you.'],
];
const at = (id, words) => `<span id="${id}">${words}</span>`;

const data = {
  '@context': 'https://schema.org',
  '@graph': [
    {
      '@type': 'WebSite',
      '@id': 'https://ferrohealth.eu/#website',
      url: 'https://ferrohealth.eu/',
      name: 'FerroHEALTH',
      inLanguage: 'en',
      publisher: { '@id': 'https://ferrohealth.eu/#publisher' },
    },
    {
      '@type': 'Organization',
      '@id': 'https://ferrohealth.eu/#publisher',
      name: 'FerroHEALTH',
      url: 'https://ferrohealth.eu/',
      logo: 'https://ferrohealth.eu/assets/brand/ferrohealth-icon.svg',
      image: 'https://ferrohealth.eu/assets/brand/ferrohealth-social.png',
      sameAs: [GH, ...products.map(({ site }) => site)],
    },
    ...products.map(({ name, text: description, site }) => ({
      '@type': 'SoftwareSourceCode',
      name,
      description,
      url: site,
      codeRepository: `${GH}/${name}`,
      programmingLanguage: 'Rust',
      license: `${GH}/${name}/blob/main/LICENSE`,
      publisher: { '@id': 'https://ferrohealth.eu/#publisher' },
    })),
  ],
};

export default () => ({
  title: 'FerroHEALTH: server software for health records, built on open standards',
  description:
    'Seven servers for hospitals, their suppliers and public bodies: health records, medical codes, exchange between formats, records at other organisations, patient numbers, access for apps, and care plans. Each does one job, over published standards.',
  data,
  main: [
    opening({
      title: 'Server software for health records, built on open standards',
      lead: 'FerroHEALTH makes seven servers for hospitals, their suppliers and public bodies. Each does one job. Run the one you need, next to the systems you already have.',
      actions: [
        ['Try the sandbox', 'https://sandbox.ferroehr.eu'],
        ['Read the documentation', '/docs/'],
        ['See the code', GH],
      ],
      picture: journey,
    }),
    section({ title: 'The products', id: 'products', body: list }),
    `<section id="how" class="wrap"><div class="section across">
<div class="section-top"><h2>How they work together</h2><div class="body">${text(
      'They talk to each other, and to the systems around them, only through published standards. You choose which ones you run. The <a href="/docs/architecture.html">documentation</a> says more.',
    )}</div></div>
${map}
${services}
</div></section>`,
    section({
      title: 'Where it stands',
      id: 'status',
      deep: true,
      body:
        say(
          'You can download and run every product today. Nothing is certified, no product has a CE marking, and the test results we publish are our own.',
        ) +
        `<ul class="stands">${stands
          .map(([id, href, name, what]) => `<li id="${id}"><a href="${href}">${name}</a>: ${what}</li>`)
          .join('\n')}</ul>`,
    }),
    section({
      title: 'Documentation',
      id: 'documentation',
      body: doors([
        {
          title: 'The products',
          about: 'Each has its own book',
          links: [
            ...products.map(({ name, book }) => [name, book]),
            ['FerroFORMS, paused', 'https://ferroforms.eu/docs/'],
          ],
        },
        {
          title: 'The family',
          about: 'What holds for all of them',
          links: [
            ['How they fit together', '/docs/architecture.html'],
            ['Licensing and trademarks', '/docs/licensing.html'],
            ['Security', '/docs/security.html'],
            ['The manufacturer', '/docs/manufacturer.html'],
            ['Complaints and incidents', '/docs/post-market.html'],
          ],
        },
        {
          title: 'The law',
          about: 'Where we stand',
          links: [
            ['EHDS readiness', '/docs/ehds/readiness.html'],
            ['Intended purpose', '/docs/ehds/intended-purpose.html'],
            ['Who is responsible for what', '/docs/ehds/shared-responsibility.html'],
            ['Cyber Resilience Act', '/docs/cra.html'],
          ],
        },
        {
          title: 'On this site',
          about: 'What you may look for',
          links: [
            [at('standards', 'The standards they speak'), '/products/#standards'],
            [at('principles', 'What holds for every product'), '/products/#principles'],
            [at('quick-start', 'Run several together'), '/products/#quick-start'],
            ['Releases', '/products/#releases'],
            [at('libraries', 'Shared libraries'), '/libraries/'],
            [at('post-quantum', 'Ready for quantum computers'), '/security/#post-quantum'],
            [at('contribute', 'Taking part'), '/docs/licensing.html#contributions'],
          ],
        },
      ]),
    }),
  ].join('\n'),
});
