// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { doors, facts, opening, pair, section, text } from '@ferrohealth/site';

import { GH } from '../products.js';

// The Business Source License is a template, so each link goes to the text a product filled in.
const licences = (names) => names.map((name) => [name, `${GH}/${name}/blob/main/LICENSE`]);

export default () => ({
  title: 'Do I need a licence for FerroHEALTH?',
  description:
    'Free to read, change, test and use for non-commercial purposes. A care provider that runs a product for its patients, or a company in its business, needs a commercial licence.',
  main: [
    opening({
      title: 'Do I need a licence?',
      lead: 'It depends on what you use the software for. The answer is the same for every product.',
    }),
    section({
      title: 'In one glance',
      body: pair([
        {
          title: 'No, it is free',
          items: [
            'Reading, changing and passing on the code, without a fee',
            'Developing, testing and trying it out',
            'Personal use, research and teaching',
            'Daily use by a public or non-profit body, if it is outside any business and delivers no paid service',
          ],
        },
        {
          title: 'Yes, a commercial licence',
          items: [
            'A hospital, clinic or care provider that runs it for its patients',
            'A company that runs it in its business',
            'Offering it to others as a service, whoever you are',
            'Selling it, alone or inside a product, whoever you are',
          ],
        },
      ]),
    }),
    section({
      title: 'Asking for one',
      body: text(
        'Write to <a href="mailto:info@cadasto.com">info@cadasto.com</a>. Cadasto B.V. makes the products and grants the licences. You can also use its <a href="https://www.cadasto.com/contact/">contact page</a>. Technical questions go to the maintainer named in each product’s repository.',
      ),
    }),
    section({
      title: 'What the licence is',
      body:
        text(
          'The Business Source License 1.1. The code is public, but this is not an open-source licence. Four years after a version is published, that version becomes open source under Apache 2.0.',
        ) +
        text(
          'This page is a summary. The LICENSE file of each product decides, and the <a href="/docs/licensing.html">documentation</a> explains it.',
        ),
    }),
    section({
      title: 'Why',
      body: facts([
        ['A care provider', 'Delivering care is a service for payment, which the free grant leaves out.'],
        [
          'A non-profit or public body',
          'Free when the use is outside any business, delivers no paid service and brings no commercial advantage.',
        ],
        ['A hosted service or a sale', 'Left out for everybody, also for those who would otherwise be free.'],
      ]),
    }),
    section({
      title: 'Medical code systems',
      body: text(
        'SNOMED CT belongs to SNOMED International, LOINC to Regenstrief, ICD to the WHO and RxNorm to the NLM. FerroTERM comes without their content. You load what you are licensed for.',
      ),
    }),
    section({
      title: 'Libraries we publish',
      body: text(
        'The Rust crates carry a licence of their own: some Apache 2.0, some the same as the servers. Each product’s licensing page lists its crates.',
      ),
    }),
    section({
      title: 'The licence texts',
      id: 'texts',
      body: doors([
        {
          title: 'Products',
          about: 'Each decides for itself',
          links: licences([
            'FerroEHR',
            'FerroTERM',
            'FerroBRIDGE',
            'FerroFED',
            'FerroPIX',
            'FerroSMART',
            'FerroTASK',
            'FerroFORMS',
          ]),
        },
        {
          title: 'Shared libraries',
          about: 'On the same terms',
          links: licences(['FerroAUDIT', 'FerroUI', 'FerroSYS']),
        },
        {
          title: 'More',
          about: 'In the documentation',
          links: [
            ['The terms explained', '/docs/licensing.html'],
            ['Names and logos', '/docs/licensing.html#trademarks-and-brand-terms'],
            ['Taking part in the code', '/docs/licensing.html#contributions'],
          ],
        },
      ]),
    }),
  ].join('\n'),
});
