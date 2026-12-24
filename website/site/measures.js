// SPDX-FileCopyrightText: Cadasto B.V.
// SPDX-License-Identifier: Apache-2.0

// The figures this site shows: each is a badge a product's CI writes, by its address, with the pass
// list or the self-assessment behind it. figures.json holds what the badges say.
import { GH } from './products.js';

const raw = 'https://raw.githubusercontent.com/FerroHEALTH';

const badges = {
  format: [
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-annex-x.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-annex-x/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-patient-summary.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-patient-summary/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-eprescription.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-eprescription/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-edispensation.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-edispensation/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-medical-test-report.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-medical-test-report/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-imaging.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-imaging/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/eehrxf-draft-discharge.json`, `${GH}/FerroBRIDGE/blob/main/conformance/eehrxf-draft-discharge/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/xtehr-crosswalk.json`, `${GH}/FerroBRIDGE/blob/main/conformance/xtehr-crosswalk/pass-list.txt`],
  ],
  profiles: [
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-core.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-core/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-laboratory.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-laboratory/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-hdr.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-hdr/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-imaging.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-imaging/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-mvc.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-mvc/pass-list.txt`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/myhealth-eu-euvac.json`, `${GH}/FerroBRIDGE/blob/main/conformance/myhealth-eu-euvac/pass-list.txt`],
  ],
  FerroEHR: [
    [`${raw}/FerroEHR/main/docs/conformance/ehds/logging.json`, 'https://ferroehr.eu/docs/dev/compliance/logging-checklist.html'],
    [`${raw}/FerroEHR/main/docs/conformance/ehds/annex-iii.json`, 'https://ferroehr.eu/docs/dev/compliance/eehrxf-annex-iii.html'],
    [`${raw}/FerroEHR/main/docs/conformance/ehds/pdf-originals.json`, 'https://ferroehr.eu/docs/dev/compliance/eehrxf-pdf-originals.html'],
  ],
  FerroAUDIT: [
    [`${raw}/FerroAUDIT/main/conformance/badges/ehds-annex-ii.json`, `${GH}/FerroAUDIT/blob/main/docs/conformance.md#the-ehds-access-records-logging-fields`],
    [`${raw}/FerroAUDIT/main/conformance/badges/xt-ehr-d8-2.json`, `${GH}/FerroAUDIT/blob/main/docs/conformance.md#xt-ehr-d82-logging-assertions`],
    [`${raw}/FerroAUDIT/main/conformance/badges/iti-81.json`, `${GH}/FerroAUDIT/blob/main/docs/conformance.md`],
    [`${raw}/FerroAUDIT/main/conformance/badges/balp-1.1.4.json`, `${GH}/FerroAUDIT/blob/main/docs/conformance.md#balp-validation`],
  ],
  FerroFED: [
    [`${raw}/FerroFED/main/conformance/myhealth-eu-badge.json`, `${GH}/FerroFED/blob/main/conformance/myhealth-eu.tsv`],
    [`${raw}/FerroFED/main/conformance/myhealth-eu/search.json`, 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html'],
    [`${raw}/FerroFED/main/conformance/myhealth-eu/core.json`, 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html'],
    [`${raw}/FerroFED/main/conformance/myhealth-eu/laboratory.json`, 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html'],
    [`${raw}/FerroFED/main/conformance/myhealth-eu/discharge.json`, 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html'],
    [`${raw}/FerroFED/main/conformance/myhealth-eu/imaging.json`, 'https://ferrofed.eu/docs/evaluate/myhealth-eu.html'],
  ],
  FerroPIX: [
    [`${raw}/FerroPIX/main/conformance/badges/pixm.json`, `${GH}/FerroPIX/blob/main/conformance/pixm/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/pdqm.json`, `${GH}/FerroPIX/blob/main/conformance/pdqm/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/pmir.json`, `${GH}/FerroPIX/blob/main/conformance/pmir/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/ehds-identifier-types.json`, `${GH}/FerroPIX/blob/main/conformance/ehds-identifier-types/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/ncp-patient-minimal.json`, `${GH}/FerroPIX/blob/main/conformance/ncp-patient-minimal/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/xtehr-patient-match.json`, `${GH}/FerroPIX/blob/main/conformance/xtehr-patient-match/pass-list.txt`],
    [`${raw}/FerroPIX/main/conformance/badges/audit.json`, `${GH}/FerroPIX/blob/main/conformance/audit/pass-list.txt`],
  ],
  FerroTERM: [
    ['https://ferroterm.eu/conformance/ehds-mvc.json', 'https://ferroterm.eu/docs/evaluate/conformance.html'],
    ['https://ferroterm.eu/conformance/ehds-art6.json', 'https://ferroterm.eu/docs/evaluate/conformance.html'],
  ],
  FerroSMART: [
    [`${raw}/FerroSMART/main/conformance/badges/pid-rulebook.json`, `${GH}/FerroSMART/blob/main/conformance/pid-attributes.tsv`],
    [`${raw}/FerroSMART/main/conformance/badges/openid4vp.json`, `${GH}/FerroSMART/blob/main/app/ferrosmart/oidf/expected.tsv`],
    [`${raw}/FerroSMART/main/conformance/badges/smart-app-launch.json`, `${GH}/FerroSMART/blob/main/app/ferrosmart/inferno/smart_stu2_2_expected.json`],
  ],
  quantum: [
    [`${raw}/FerroEHR/main/conformance/badges/post-quantum.json`, `${GH}/FerroEHR/blob/main/docs/post-quantum.md`],
    ['https://ferroterm.eu/conformance/post-quantum.json', `${GH}/FerroTERM/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroBRIDGE/main/conformance/badges/post-quantum.json`, `${GH}/FerroBRIDGE/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroFED/main/conformance/post-quantum-badge.json`, `${GH}/FerroFED/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroPIX/main/conformance/badges/post-quantum.json`, `${GH}/FerroPIX/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroSMART/main/conformance/badges/post-quantum.json`, `${GH}/FerroSMART/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroTASK/main/conformance/badges/post-quantum.json`, `${GH}/FerroTASK/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroSYS/main/conformance/badges/post-quantum.json`, `${GH}/FerroSYS/blob/main/docs/post-quantum.md`],
    [`${raw}/FerroAUDIT/main/conformance/badges/post-quantum.json`, `${GH}/FerroAUDIT/blob/main/docs/post-quantum.md`],
  ],
};

// A badge's label in plain words. What a label says after these words, a version among them, stays.
const words = [
  [/^Annex X groups served/, 'Parts of the draft exchange format served'],
  [/^Patient Summary/, 'Patient summary'],
  [/^ePrescription/, 'Electronic prescription'],
  [/^eDispensation/, 'Electronic dispensation'],
  [/^Core /, 'MyHealth@EU core profiles '],
  [/^Imaging (?=\d)/, 'MyHealth@EU imaging report '],
  [/^Xt-EHR (\S+) crosswalk/, 'Elements of the draft read against the models of Xt-EHR $1'],
  [/^Laboratory /, 'MyHealth@EU laboratory report '],
  [/^HDR /, 'MyHealth@EU discharge report '],
  [/^MVC /, 'MyHealth@EU value sets '],
  [/^EuVAC /, 'MyHealth@EU vaccination '],
  [/^Annex III from the RM/, 'Annex III metadata taken from the record'],
  [/^Xt-EHR (D8\.2) [\d-]+$/, 'Logging assertions of Xt-EHR $1'],
  [/^PDF\/A originals/, 'PDF/A originals kept unchanged'],
  [/^EHDS Annex II/, 'Logging requirements, EHDS Annex II'],
  [/^ITI-81/, 'Reading the log back, IHE ITI-81'],
  [/^BALP ([\d.]+) patterns/, 'Audit patterns, IHE BALP $1'],
  [/^MyHealth@EU catalogue v/, 'MyHealth@EU requirements, self-assessed, '],
  [/^NCP API (\S+) search/, 'Searches of a national contact point answered, $1'],
  [/^MyHealth@EU NCP API (\S+)$/, 'Patients in the short form of the MyHealth@EU NCP API $1'],
  [/^EEHRxF Annex X identifiers/, 'Identifier types of the draft exchange format'],
  [/^MyHealth@EU MVC (\S+) import/, 'Value sets of a made-up package in the form of the MyHealth@EU catalogue $1, imported and answered'],
  [/^EEHRxF draft (\S+) Art 6/, 'Code systems of the draft exchange format of $1, each loader tested with made-up or freely licensed files'],
  [/^EUDI PID Rulebook/, 'Attributes of the identity wallet, PID Rulebook'],
  [/^OpenID4VP (\S+) negative tests/, 'Faulty wallet answers refused, OpenID4VP $1'],
];
const plain = (label) => {
  const [from, to] = words.find(([form]) => form.test(label)) ?? [];
  return from ? label.replace(from, to) : label;
};

/** The rows of one group, from what `figures.json` holds: the name, the result and its record. */
export const measured = (file, group) =>
  badges[group].map(([badge, record]) => {
    const { label, message } = file.badges[badge];
    const library = group === 'FerroAUDIT' ? ', in FerroAUDIT' : '';
    return [plain(label) + library, message, record];
  });

/** The share of uses that are safe against quantum computers, by product: its repository names it. */
export const quantum = (file) =>
  badges.quantum.map(([badge, record]) => [record.split('/')[4], file.badges[badge].message, record]);

/** How many of the MyHealth@EU requirements FerroFED does not meet, and of how many. */
export const unmet = (file) => {
  const [met, all] = file.badges[badges.FerroFED[0][0]].message.match(/\d+/g).map(Number);
  return { missing: all - met, all };
};
