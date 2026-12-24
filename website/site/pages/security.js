// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { facts, figures as list, heading, note, opening, section, text } from '@ferrohealth/site';

import { quantum } from '../measures.js';

export default async ({ record }) => ({
  title: 'Security at FerroHEALTH',
  description:
    'How to report a weakness in a FerroHEALTH product, how fast a fix comes and how it reaches you, and which uses of encryption are ready for quantum computers.',
  main: [
    opening({
      title: 'Found a weakness? Tell us privately',
      lead: 'Write to <a href="mailto:security@cadasto.com">security@cadasto.com</a>, or use the private report form of the product on GitHub. Please open no public issue, and never send patient data.',
    }),
    section({
      title: 'What you can expect',
      id: 'reporting',
      body:
        text(
          'An answer within about five working days and a first judgement within about ten. Once we have confirmed the problem, we aim to publish a fix within:',
        ) +
        facts([
          ['Critical', '7 days'],
          ['High', '30 days'],
          ['Medium', '90 days'],
          ['Low', 'the next release'],
        ]),
    }),
    section({
      title: 'How a fix reaches you',
      body: text(
        'In a new release. Only the newest release gets fixes, so stay on it. For every weakness we fix, we publish how serious it is and which versions it affects.',
      ),
    }),
    section({
      title: 'What you can check yourself',
      body: text(
        'The code of every product is public. Each release comes with a list of its components and signed proof of where it was built.',
      ),
    }),
    section({
      title: 'Ready for quantum computers',
      id: 'post-quantum',
      body:
        text(
          'Records stay sensitive for decades. The European roadmap counts them among the uses that move to new encryption by the end of 2030. Every product and library offers it first for its connections, and accepts it for signatures where a standard exists.',
        ) +
        list(quantum(await record('figures.json'))) +
        note(
          'The uses each counts as safe, of those a standard covers. FerroAUDIT counts all its uses. The list behind each figure names the uses with their method and says how they are counted.',
        ) +
        heading('What is used') +
        facts([
          [
            'Connections',
            'TLS 1.3 with the hybrid key exchange X25519MLKEM768 first (RFC 10024), and ML-DSA certificates (RFC 9881).',
          ],
          ['Tokens', 'ML-DSA signatures (RFC 9964) wherever a product signs or checks them.'],
          [
            'Records',
            'FerroEHR signs versions, log checkpoints and seals with ML-DSA-65 and Ed25519 together (RFC 9980).',
          ],
        ]) +
        heading('What is not safe yet, and why') +
        facts([
          [
            'No standard yet',
            'TLS 1.2, used only with a system that cannot do better and only where you allow it. SAML signatures and encryption, encrypted wallet answers, public-key webhook signatures, the Nuts network, and the checksum in FerroFED’s document list, which FHIR fixes at SHA-1.',
          ],
          [
            'The other side',
            'An app, wallet or sign-in system that signs the old way. A trusted list or system with an old certificate. GitHub’s and Sigstore’s signatures on our releases. SNOMED International’s feed, which gives only an MD5 checksum.',
          ],
          [
            'Your settings',
            'A certificate or key of the old kind that you configure, in FerroFED or FerroSMART, and tokens for an app that keeps the older default.',
          ],
          ['The operating system', 'macOS refuses the new certificates, and no test shows that Windows accepts them.'],
          ['Hardware', 'FerroEHR’s licence key stays with the older method until a hardware key can hold the new one.'],
          [
            'One known exception',
            'FerroTERM’s link to the Dutch national terminology server starts at TLS 1.2, because that server speaks nothing newer.',
          ],
        ]),
    }),
    section({
      title: 'Certificates',
      body: text(
        'No product is certified. Its maker, Cadasto B.V., holds ISO 9001, ISO/IEC 27001 and NEN 7510 for its own organisation. That never makes a product certified.',
      ),
    }),
    section({
      title: 'The full policy',
      body: text(
        '<a href="/docs/security.html">Reporting, fixes and support</a> in the documentation, with what we report to the authorities.',
      ),
    }),
  ].join('\n'),
});
