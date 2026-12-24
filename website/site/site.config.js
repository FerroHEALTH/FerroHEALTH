// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

/** @type {import('@ferrohealth/site').Site} */
export default {
  brand: 'ferrohealth',
  name: 'FerroHEALTH',
  url: 'https://ferrohealth.eu',
  mark: '/assets/brand/ferrohealth-icon-dark.svg',
  favicon: '/assets/brand/favicon.svg',
  card: '/assets/brand/ferrohealth-social.png',
  nav: [
    ['Products', '/products/'],
    ['EHDS', '/ehds/'],
    ['Libraries', '/libraries/'],
    ['Security', '/security/'],
    ['Licence', '/licence/'],
    ['Documentation', '/docs/'],
    ['GitHub', 'https://github.com/FerroHEALTH'],
  ],
  footer: {
    links: [
      ['info@cadasto.com', 'mailto:info@cadasto.com'],
      ['Trademarks and brand terms', '/docs/licensing.html#trademarks-and-brand-terms'],
    ],
    small:
      'openEHR® is a registered trademark of the openEHR Foundation, HL7® and FHIR® of Health Level Seven International, and SNOMED CT® of SNOMED International. None of them endorses FerroHEALTH.',
  },
};
