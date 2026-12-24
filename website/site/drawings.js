// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

// The drawing of each product, the same as on the product's own site.
import { answer, arrow, box, drawing, faint, label, main, rule, stack, verdict } from '@ferrohealth/site';

const about = (what, name, more = '') => label(what) + main(name) + (more && `<p>${more}</p>`);
const glucose = (who, format) => label(who) + main('Glucose<br>5.4 mmol/L') + `<p>${format}</p>`;
const places = (names, own) => stack(names.map((name) => box(main(name, 'small'), { own })));

export const drawings = {
  FerroEHR: drawing(
    'ferroehr',
    'A ward, a laboratory and a general practice write into one record of a patient. The record keeps every version: a blood pressure of 182 over 82 was corrected to 128 over 82, and both are kept. The application of today, that of tomorrow and a question over all records read from it.',
    [
      places(['Ward', 'Laboratory', 'General practice']),
      arrow,
      box(
        main('One patient, one record') +
          '<p>Written in an open standard, openEHR</p>' +
          rule +
          about('Blood pressure, version 2', '128/82 mm Hg') +
          rule +
          label('Version 1, corrected and kept') +
          faint('182/82 mm Hg'),
        { own: true, share: 2 },
      ),
      arrow,
      stack([
        box(main('The application of today', 'small')),
        box(main('The application after it', 'small')),
        box(label('A question') + main('Whose blood pressure is too high?', 'small')),
      ]),
    ],
  ),
  FerroTERM: drawing(
    'ferroterm',
    'An application asks about the code I10. FerroTERM answers with its name, essential primary hypertension, with the group it belongs to, diseases of the circulatory system, and with the matching code in another code system.',
    [
      box(label('A code in a record') + main('I10', 'huge')),
      arrow,
      box(
        about('What is it called?', 'Essential (primary) hypertension') +
          rule +
          about('Where does it belong?', 'Diseases of the circulatory system') +
          rule +
          about('What is it in another code system?', 'The matching code, from a map you load'),
        { own: true, share: 4 },
      ),
    ],
  ),
  FerroBRIDGE: drawing(
    'ferrobridge',
    'A laboratory sends a glucose of 5.4 millimoles per litre in HL7 Version 2. FerroBRIDGE writes it into the health record in openEHR, and gives it out in HL7 FHIR to another system and in OMOP to a research database. The value is 5.4 everywhere.',
    [
      box(glucose('The laboratory sends', 'in HL7 Version 2')),
      arrow,
      box(glucose('The health record holds', 'in openEHR'), { own: true }),
      arrow,
      stack([box(glucose('Another system reads', 'in HL7 FHIR')), box(glucose('Research holds', 'in OMOP'))]),
    ],
  ),
  FerroFED: drawing(
    'ferrofed',
    'A doctor asks which medicines a patient uses. FerroFED asks a hospital, a general practice and a nursing home at once, and gives one answer that says where each part came from. It keeps no copy.',
    [
      box(about('One question', 'Which medicines does this patient use?')),
      arrow,
      places(['Hospital', 'General practice', 'Nursing home'], true),
      arrow,
      box(
        label('One answer') +
          [
            ['Enoxaparin', 'hospital'],
            ['Metformin', 'general practice'],
            ['Paracetamol', 'nursing home'],
          ]
            .map(([medicine, place]) => main(medicine, 'small') + label(`from the ${place}`))
            .join('') +
          rule +
          label('FerroFED keeps no copy'),
        { share: 2 },
      ),
    ],
  ),
  FerroPIX: drawing(
    'ferropix',
    'Three organisations each know a patient by their own number: 4821 at the hospital, 1177 at the general practice and 9034 at the laboratory. FerroPIX knows they are one person. When two records almost match, with the same name and birth date but another phone number, a person compares them and decides.',
    [
      box(
        answer('Hospital', '<b>4821</b>') + answer('General practice', '<b>1177</b>') + answer('Laboratory', '<b>9034</b>'),
      ),
      arrow,
      box(about('Three numbers', 'One person'), { own: true }),
    ],
    [
      box(about('Same name, same birth date, another phone', 'Two records that almost match')),
      arrow,
      box(about('FerroPIX is not sure', 'A person compares and decides'), { own: true }),
    ],
  ),
  FerroSMART: drawing(
    'ferrosmart',
    'An app asks for a patient’s test results, medicines and notes. The patient or the hospital allows the results and the medicines and refuses the notes. The app gets only what was allowed, until they end it.',
    [
      box(about('An app asks', 'May I see this record?')),
      arrow,
      box(
        label('The patient or the hospital says') +
          answer('<b>Test results</b>', verdict(true)) +
          answer('<b>Medicines</b>', verdict(true)) +
          answer('<b>Notes</b>', verdict(false)),
        { own: true, share: 2 },
      ),
      arrow,
      box(about('The app sees', 'Results and medicines', 'until the patient or the hospital ends it')),
    ],
  ),
  FerroTASK: drawing(
    'ferrotask',
    'A care plan for a suspected infection. A nurse takes blood, done at 09:40. A doctor judges the result, due at 10:30. If it is an infection, a nurse starts antibiotics within the hour. If it is not, a nurse checks again at 14:00.',
    [
      box(about('Nurse', 'Take blood', 'done at 09:40')),
      arrow,
      box(about('Doctor', 'Judge the result', 'due at 10:30'), { own: true }),
      arrow,
      stack([
        box(about('If it is an infection', 'Start antibiotics', 'nurse, within the hour')),
        box(about('If it is not', 'Check again', 'nurse, at 14:00')),
      ]),
    ],
  ),
};
