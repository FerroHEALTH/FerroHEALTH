// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

import { opening } from '@ferrohealth/site';

export default () => ({
  title: 'No page stands here · FerroHEALTH',
  description: 'The page may have moved, or the address has a typing error.',
  hidden: true,
  main: opening({
    title: 'No page stands here',
    lead: 'It may have moved, or the address has a typing error.',
    actions: [
      ['To the first page', '/'],
      ['Documentation', '/docs/'],
      ['The products', '/products/'],
    ],
  }),
});
