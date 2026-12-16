-- STEP 3 of 4: the scheme data (generated from data/schemes.json). Paste into Supabase -> SQL Editor -> Run.
-- Safe to run again: it replaces all scheme data.
-- Data compiled from official sources on 2026-12-15. Always re-check rules before relying on them.

begin;
delete from schemes;  -- rules, documents and notes are removed with it (on delete cascade)

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pm_kisan', 'PM-KISAN (Pradhan Mantri Kisan Samman Nidhi)', 'Central', 'Agriculture', 'Income support of Rs 6,000 per year per eligible landholding farmer family, paid as three instalments of Rs 2,000 directly into the bank account.', 'https://pmkisan.gov.in', 'https://pib.gov.in/PressReleasePage.aspx?PRID=1575610', 'Exclusions come from the PIB release; the amount and documents come from the official PM-KISAN FAQ. The myScheme page gave no answers. The pmkisan.gov.in site could not be fetched during research, so the apply link is unverified.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pm_kisan', 0, 'occupation', '=', 'farmer');
insert into rules (scheme_id, grp, field, op, value) values ('pm_kisan', 0, 'owns_land', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('pm_kisan', 0, 'has_bank_account', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('pm_kisan', 0, 'family_pays_income_tax', '=', 'no');
insert into documents (scheme_id, doc) values ('pm_kisan', 'Aadhaar number (or enrolment number)');
insert into documents (scheme_id, doc) values ('pm_kisan', 'Bank account number and IFSC');
insert into documents (scheme_id, doc) values ('pm_kisan', 'Land records');
insert into documents (scheme_id, doc) values ('pm_kisan', 'Mobile number (optional)');
insert into notes (scheme_id, note) values ('pm_kisan', 'Institutional landholders are not eligible');
insert into notes (scheme_id, note) values ('pm_kisan', 'Not eligible if a family member is a current or former minister, MP, MLA, MLC, mayor or district panchayat chairperson');
insert into notes (scheme_id, note) values ('pm_kisan', 'Not eligible if a family member is a serving or retired government employee (Class IV / MTS staff excepted) or a pensioner receiving Rs 10,000 or more per month');
insert into notes (scheme_id, note) values ('pm_kisan', 'Not eligible if a family member is a registered doctor, engineer, lawyer, chartered accountant or architect');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('ab_pmjay', 'Ayushman Bharat PM-JAY', 'Central', 'Health', 'Cashless health cover of up to Rs 5,00,000 per family per year for listed secondary and tertiary hospital care.', 'https://myscheme.gov.in/schemes/ab-pmjay', 'https://myscheme.gov.in/schemes/ab-pmjay', 'Eligibility depends on the SECC 2011 listing, listed urban occupations or RSBY cards, not on age or income. The BPL question here is only an approximation. The page says no new families can be added in this phase.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('ab_pmjay', 0, 'is_bpl', '=', 'yes');
insert into documents (scheme_id, doc) values ('ab_pmjay', 'Aadhaar or other government ID');
insert into documents (scheme_id, doc) values ('ab_pmjay', 'Ration card or other family ID');
insert into notes (scheme_id, note) values ('ab_pmjay', 'Your family must be on the SECC 2011 / PM-JAY list; check by name or ration card at the nearest empanelled hospital or Ayushman Mitra desk');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmuy', 'PM Ujjwala Yojana (PMUY)', 'Central', 'Women and Child', 'Deposit-free LPG connection for adult women from poor households, with government support of Rs 2,200 per connection and a free first refill and stove from the oil marketing company.', 'https://www.pmuy.gov.in', 'https://mopng.gov.in/files/marketing/lpg/75L-PMUY-SoP-10102023-(1).pdf', 'Criteria come from the Ministry of Petroleum SOP. It says only ''adult woman'', so age 18 is our reading. The pmuy.gov.in site showed ''under maintenance'' during research, so the apply link is unverified.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmuy', 0, 'gender', '=', 'female');
insert into rules (scheme_id, grp, field, op, value) values ('pmuy', 0, 'age', '>=', '18');
insert into rules (scheme_id, grp, field, op, value) values ('pmuy', 0, 'has_lpg', '=', 'no');
insert into documents (scheme_id, doc) values ('pmuy', 'Simplified KYC form');
insert into documents (scheme_id, doc) values ('pmuy', 'Proof of identity');
insert into documents (scheme_id, doc) values ('pmuy', 'Proof of address');
insert into documents (scheme_id, doc) values ('pmuy', 'Proof of family composition (ration card or state document)');
insert into documents (scheme_id, doc) values ('pmuy', 'Aadhaar of applicant and adult family members');
insert into documents (scheme_id, doc) values ('pmuy', 'Bank account number and IFSC');
insert into documents (scheme_id, doc) values ('pmuy', 'Undertaking that no exclusion applies');
insert into notes (scheme_id, note) values ('pmuy', 'Household must fall in a listed group (for example SC/ST, PMAY-G beneficiary, Antyodaya, most backward classes, SECC-listed or the 14-point poor household list)');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('atal_pension_yojana', 'Atal Pension Yojana (APY)', 'Central', 'Pension', 'Guaranteed minimum monthly pension of Rs 1,000 to Rs 5,000 (chosen at enrolment) from age 60, with the same pension to the spouse and the corpus to the nominee.', 'https://pfrda.org.in/web/pfrda/schemes/atal-pension-yojana-apy', 'https://pfrda.org.in/web/pfrda/schemes/atal-pension-yojana-apy', 'Age 18 to 40, bank account and the income tax exclusion are confirmed on myScheme. Neither official page gives a formal document list.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('atal_pension_yojana', 0, 'age', '>=', '18');
insert into rules (scheme_id, grp, field, op, value) values ('atal_pension_yojana', 0, 'age', '<=', '40');
insert into rules (scheme_id, grp, field, op, value) values ('atal_pension_yojana', 0, 'has_bank_account', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('atal_pension_yojana', 0, 'self_pays_income_tax', '=', 'no');
insert into documents (scheme_id, doc) values ('atal_pension_yojana', 'APY registration form');
insert into documents (scheme_id, doc) values ('atal_pension_yojana', 'Savings bank or post office account');
insert into documents (scheme_id, doc) values ('atal_pension_yojana', 'Aadhaar-based KYC');
insert into notes (scheme_id, note) values ('atal_pension_yojana', 'Not open to anyone who is or has been an income tax payer (applies from 1 October 2022)');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmay_g', 'PM Awas Yojana - Gramin (PMAY-G)', 'Central', 'Housing', 'Financial assistance for building a pucca house with basic amenities (Rs 1.20 lakh in plain areas), plus toilet support and 95 days of MGNREGA work.', 'https://www.myscheme.gov.in/schemes/pmay-g', 'https://www.pib.gov.in/PressReleasePage.aspx?PRID=2074713', 'Criteria come from a PIB release. Its exclusion list looks incomplete. Selection is by the SECC 2011 / Awaas+ list and Gram Sabha verification, not by a BPL flag.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmay_g', 0, 'area', '=', 'rural');
insert into rules (scheme_id, grp, field, op, value) values ('pmay_g', 0, 'has_pucca_house', '=', 'no');
insert into rules (scheme_id, grp, field, op, value) values ('pmay_g', 0, 'has_bank_account', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('pmay_g', 0, 'family_pays_income_tax', '=', 'no');
insert into documents (scheme_id, doc) values ('pmay_g', 'Aadhaar (for payments and face authentication)');
insert into documents (scheme_id, doc) values ('pmay_g', 'Bank or post office account');
insert into notes (scheme_id, note) values ('pmay_g', 'Your household must be on the Awaas+ / SECC list verified by the Gram Sabha');
insert into notes (scheme_id, note) values ('pmay_g', 'Not eligible with household income above Rs 15,000 per month, a Kisan Credit Card limit of Rs 50,000 or more, a government employee in the family, a refrigerator, a landline phone or more than 2.5 acres of irrigated land');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('sukanya_samriddhi_yojana', 'Sukanya Samriddhi Yojana', 'Central', 'Banking and Insurance', 'Small-savings account for a girl child''s education and marriage with deposits from Rs 250 up to Rs 1,50,000 per year, interest on the balance, maturity 21 years after opening.', 'https://www.myscheme.gov.in/schemes/ssy', 'https://IndiaPost.gov.in/VAS/DOP_PDFFiles/Savings%20Bank/Sukanya%20Samriddhi%20Account%20Scheme%202019%20English.pdf', 'Rules come from the India Post 2019 scheme document. The girl must not have turned 10 on the opening date. The interest rate changes every quarter and is not shown here.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('sukanya_samriddhi_yojana', 0, 'girl_child_under_10', '=', 'yes');
insert into documents (scheme_id, doc) values ('sukanya_samriddhi_yojana', 'Account opening form');
insert into documents (scheme_id, doc) values ('sukanya_samriddhi_yojana', 'Girl child''s birth certificate');
insert into documents (scheme_id, doc) values ('sukanya_samriddhi_yojana', 'Guardian''s identity documents (Aadhaar, PAN)');
insert into notes (scheme_id, note) values ('sukanya_samriddhi_yojana', 'One account per girl child; at most two girls per family (more only for twins or triplets)');
insert into notes (scheme_id, note) values ('sukanya_samriddhi_yojana', 'The girl and the guardian must be resident Indian citizens; a parent or guardian opens the account');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('ladki_bahin', 'Mukhyamantri Majhi Ladki Bahin Yojana', 'Maharashtra', 'Women and Child', 'Rs 1,500 per month in financial assistance, paid by direct bank transfer to eligible women.', 'https://ladakibahin.maharashtra.gov.in/', 'https://myscheme.gov.in/schemes/mmlby', 'Criteria come from the myScheme page (undated copy). A July 2026 news report says a verification drive removed about 92 lakh beneficiaries by applying these existing rules, with no new rules reported. The official site could not be fetched, so the apply link is unverified.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'gender', '=', 'female');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'age', '>=', '21');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'age', '<=', '65');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'income', '<=', '250000');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'has_bank_account', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'family_pays_income_tax', '=', 'no');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'govt_employee_family', '=', 'no');
insert into rules (scheme_id, grp, field, op, value) values ('ladki_bahin', 0, 'has_four_wheeler', '=', 'no');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Applicant photograph');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Aadhaar card');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Domicile certificate (or ration card, voter ID, birth certificate or school leaving certificate issued 15+ years ago)');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Income certificate (not needed with a yellow or orange ration card)');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Marriage certificate (if not on ration card)');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Aadhaar-linked bank account details');
insert into documents (scheme_id, doc) values ('ladki_bahin', 'Affirmation letter');
insert into notes (scheme_id, note) values ('ladki_bahin', 'Not eligible if you already get Rs 1,500 or more per month under another government scheme');
insert into notes (scheme_id, note) values ('ladki_bahin', 'Not eligible if a family member is a present or former MP or MLA, or holds a board or corporation post');
insert into notes (scheme_id, note) values ('ladki_bahin', 'Only one unmarried woman per family is eligible');
insert into notes (scheme_id, note) values ('ladki_bahin', 'e-KYC verification is required to keep receiving payments');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('mjpjay', 'Mahatma Jyotirao Phule Jan Arogya Yojana (MJPJAY)', 'Maharashtra', 'Health', 'Cashless hospitalisation cover of up to Rs 1,50,000 per family per policy year (Rs 2,50,000 for renal transplant) at empanelled hospitals.', 'https://www.myscheme.gov.in/schemes/mjpjay', 'https://www.myscheme.gov.in/schemes/mjpjay', 'Eligibility is group-based. Other sources say the cover was raised to Rs 5 lakh under the combined PM-JAY scheme; that was not verified here.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('mjpjay', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('mjpjay', 0, 'ration_card', 'IN', 'yellow,orange,antyodaya');
insert into documents (scheme_id, doc) values ('mjpjay', 'Valid ration card');
insert into documents (scheme_id, doc) values ('mjpjay', 'Photo ID');
insert into documents (scheme_id, doc) values ('mjpjay', '7/12 extract or revenue officer certificate (white-card farmer families in the listed districts)');
insert into notes (scheme_id, note) values ('mjpjay', 'Orange ration card holders need family income up to Rs 1,00,000');
insert into notes (scheme_id, note) values ('mjpjay', 'Annapurna ration cards also qualify');
insert into notes (scheme_id, note) values ('mjpjay', 'White-card farmer families in 14 listed districts (Aurangabad, Jalna, Beed, Parbhani, Hingoli, Latur, Nanded, Osmanabad, Amravati, Akola, Buldhana, Washim, Yavatmal, Wardha) also qualify');
insert into notes (scheme_id, note) values ('mjpjay', 'Also open to orphanage children, ashram school students, old age home residents, approved journalists and registered construction workers');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('shravan_bal_pension', 'Shravan Bal Seva Rajya Nivrutti Vetan Yojana', 'Maharashtra', 'Pension', 'Monthly old age pension for destitute persons aged 65 or above (Rs 600 as stated on the district government page; the amount may have been revised).', 'https://sjsa.maharashtra.gov.in/mr/scheme-category/special-assistance', 'https://pune.gov.in/?p=23813', 'No myScheme page was found, so this uses the Pune district government page. Non-BPL applicants need family income below Rs 21,000; BPL-listed applicants have no income cap. The document list was not readable and the apply link is unverified.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('shravan_bal_pension', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('shravan_bal_pension', 0, 'age', '>=', '65');
insert into rules (scheme_id, grp, field, op, value) values ('shravan_bal_pension', 1, 'is_bpl', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('shravan_bal_pension', 1, 'income', '<=', '21000');
insert into notes (scheme_id, note) values ('shravan_bal_pension', 'You must be destitute');
insert into notes (scheme_id, note) values ('shravan_bal_pension', 'Apply at the Collector, Tahsildar or Talathi office, which will tell you the current document list');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('sanjay_gandhi_niradhar', 'Sanjay Gandhi Niradhar Anudan Yojana', 'Maharashtra', 'Social Welfare', 'Monthly assistance for destitute persons (Rs 600 for one beneficiary, Rs 900 for a family with two or more, as stated on the district government page; amounts may have been revised).', 'https://sjsa.maharashtra.gov.in/mr/scheme-category/special-assistance', 'https://pune.gov.in/?p=23804', 'No myScheme page was found, so this uses the Pune district government page. ''Below 65 years'' is read as age 64 or less. The document list was not readable and the apply link is unverified.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('sanjay_gandhi_niradhar', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('sanjay_gandhi_niradhar', 0, 'age', '<=', '64');
insert into rules (scheme_id, grp, field, op, value) values ('sanjay_gandhi_niradhar', 0, 'income', '<=', '21000');
insert into rules (scheme_id, grp, field, op, value) values ('sanjay_gandhi_niradhar', 0, 'vulnerability', 'IN', 'disability,critical_illness,destitute_widow,destitute_divorced,orphan');
insert into notes (scheme_id, note) values ('sanjay_gandhi_niradhar', 'Open to orphans, persons with a disability, persons with critical illness (TB, cancer, AIDS, leprosy), destitute widows, destitute divorced women and similar groups');
insert into notes (scheme_id, note) values ('sanjay_gandhi_niradhar', 'People aged 65 or above are covered by the Shravan Bal scheme instead');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('shahu_maharaj_fee_scholarship', 'Rajarshi Chhatrapati Shahu Maharaj Shikshan Shulkh Shishyavrutti Yojana (EBC)', 'Maharashtra', 'Education', 'Reimbursement of tuition and exam fees: 50% for male students and 100% for female students, paid to the student''s Aadhaar-linked bank account.', 'https://mahadbt.maharashtra.gov.in/', 'https://mahadbt.maharashtra.gov.in/SchemeData/SchemeData?str=E9DDFA703C38E51A7F4D327BDEB7125DE0BA4AE1C51180C272281017EBEF6F7C', 'Criteria cover the technical and professional course version on MahaDBT. Other departments run similarly named versions that were not checked.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('shahu_maharaj_fee_scholarship', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('shahu_maharaj_fee_scholarship', 0, 'occupation', '=', 'student');
insert into rules (scheme_id, grp, field, op, value) values ('shahu_maharaj_fee_scholarship', 0, 'income', '<=', '800000');
insert into rules (scheme_id, grp, field, op, value) values ('shahu_maharaj_fee_scholarship', 0, 'has_bank_account', '=', 'yes');
insert into documents (scheme_id, doc) values ('shahu_maharaj_fee_scholarship', '10th (SSC) and later marksheets');
insert into documents (scheme_id, doc) values ('shahu_maharaj_fee_scholarship', 'Maharashtra domicile certificate');
insert into documents (scheme_id, doc) values ('shahu_maharaj_fee_scholarship', 'Previous year family income certificate');
insert into documents (scheme_id, doc) values ('shahu_maharaj_fee_scholarship', 'Undertaking of no more than 2 beneficiaries in the family');
insert into documents (scheme_id, doc) values ('shahu_maharaj_fee_scholarship', 'CAP-related document');
insert into notes (scheme_id, note) values ('shahu_maharaj_fee_scholarship', 'Admission must be through the Centralized Admission Process (CAP), not to a deemed or private university');
insert into notes (scheme_id, note) values ('shahu_maharaj_fee_scholarship', 'Not available if you already get another scholarship or stipend');
insert into notes (scheme_id, note) values ('shahu_maharaj_fee_scholarship', 'Attendance must be at least 50% in the previous semester; a gap of 2 or more years in the course disqualifies');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('ramai_awas_gharkul', 'Ramai Awas (Gharkul) Scheme for SC and Nav-Buddha', 'Maharashtra', 'Housing', 'Housing assistance of Rs 1,00,000 (rural), Rs 1,50,000 (municipal area) or Rs 2,00,000 (municipal corporation area).', 'https://sjsa.maharashtra.gov.in/', 'https://www.publicservicesmap.in/schemes/ramai-awas-gharkul-scheme-for-sc-nav-buddha-urban-and-rural--rassnb?lang=en', 'The myScheme page failed to load, so this reads a third-party mirror that says it republishes myScheme. Re-check on myScheme. The income limit varies by area, so the highest limit is used here. Nav-Buddha applicants are treated as SC.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('ramai_awas_gharkul', 0, 'in_maharashtra', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('ramai_awas_gharkul', 0, 'category', '=', 'SC');
insert into rules (scheme_id, grp, field, op, value) values ('ramai_awas_gharkul', 0, 'years_in_maharashtra', '>=', '15');
insert into rules (scheme_id, grp, field, op, value) values ('ramai_awas_gharkul', 0, 'owns_land', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('ramai_awas_gharkul', 0, 'income', '<=', '200000');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Residential / domicile certificate');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Caste certificate');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Aadhaar card');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Address proof');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Identity card');
insert into documents (scheme_id, doc) values ('ramai_awas_gharkul', 'Passport-size photo');
insert into notes (scheme_id, note) values ('ramai_awas_gharkul', 'Family income limit depends on area: Rs 1 lakh (rural), Rs 1.5 lakh (municipal area), Rs 2 lakh (municipal corporation)');
insert into notes (scheme_id, note) values ('ramai_awas_gharkul', 'Only one beneficiary per family, and not if you already got a government housing benefit');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmjjby', 'PM Jeevan Jyoti Bima Yojana (PMJJBY)', 'Central', 'Banking and Insurance', 'Renewable one-year life insurance cover of Rs 2 lakh for death from any cause, for an annual premium of Rs 436 auto-debited from the bank account.', 'https://financialservices.gov.in/node/3465', 'https://financialservices.gov.in/node/3465', 'Age 18 to 50 and a bank account are confirmed on myScheme. No required documents were listed; enrolment is through the bank.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmjjby', 0, 'age', '>=', '18');
insert into rules (scheme_id, grp, field, op, value) values ('pmjjby', 0, 'age', '<=', '50');
insert into rules (scheme_id, grp, field, op, value) values ('pmjjby', 0, 'has_bank_account', '=', 'yes');
insert into notes (scheme_id, note) values ('pmjjby', 'Enrol through your bank, usually with a consent and auto-debit form');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmsby', 'PM Suraksha Bima Yojana (PMSBY)', 'Central', 'Banking and Insurance', 'Renewable one-year accident insurance: Rs 2 lakh on accidental death or total disability and Rs 1 lakh on partial disability, for Rs 20 per year.', 'https://financialservices.gov.in/node/3464', 'https://financialservices.gov.in/node/3464', 'Criteria come from the Department of Financial Services page; the myScheme page had no answers. No required documents were listed.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmsby', 0, 'age', '>=', '18');
insert into rules (scheme_id, grp, field, op, value) values ('pmsby', 0, 'age', '<=', '70');
insert into rules (scheme_id, grp, field, op, value) values ('pmsby', 0, 'has_bank_account', '=', 'yes');
insert into notes (scheme_id, note) values ('pmsby', 'Enrol through your bank and consent to the yearly auto-debit');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('ignoaps', 'Indira Gandhi National Old Age Pension Scheme (NSAP)', 'Central', 'Pension', 'Central monthly pension of Rs 200 for ages 60 to 79 and Rs 500 from age 80, for people below the poverty line. States may add their own amount.', 'https://www.myscheme.gov.in/schemes/nsap-ignoaps', 'https://www.myscheme.gov.in/schemes/nsap-ignoaps', 'The myScheme page says BPL and 60 years or above. The Maharashtra top-up and the state BPL definition were not verified. The document list on myScheme was empty.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('ignoaps', 0, 'age', '>=', '60');
insert into rules (scheme_id, grp, field, op, value) values ('ignoaps', 0, 'is_bpl', '=', 'yes');
insert into notes (scheme_id, note) values ('ignoaps', 'In Maharashtra this is usually paid together with the state''s Shravan Bal pension; ask the Tahsildar or Talathi office');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmmvy', 'PM Matru Vandana Yojana (PMMVY)', 'Central', 'Women and Child', 'Cash maternity benefit of Rs 5,000 in instalments for the first living child, and Rs 6,000 for a second child if it is a girl.', 'https://myscheme.gov.in/schemes/pmmvy', 'https://myscheme.gov.in/schemes/pmmvy', 'The myScheme page lists several alternative eligible groups and its wording conflicts with other official summaries, so no income or category rule is applied here.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmmvy', 0, 'gender', '=', 'female');
insert into rules (scheme_id, grp, field, op, value) values ('pmmvy', 0, 'age', '>=', '19');
insert into rules (scheme_id, grp, field, op, value) values ('pmmvy', 0, 'pregnant_or_new_mother', '=', 'yes');
insert into rules (scheme_id, grp, field, op, value) values ('pmmvy', 0, 'has_bank_account', '=', 'yes');
insert into documents (scheme_id, doc) values ('pmmvy', 'Aadhaar card');
insert into documents (scheme_id, doc) values ('pmmvy', 'Aadhaar-linked bank or post office account');
insert into documents (scheme_id, doc) values ('pmmvy', 'Proof of eligibility');
insert into documents (scheme_id, doc) values ('pmmvy', 'MCP / RCH card');
insert into documents (scheme_id, doc) values ('pmmvy', 'Child birth certificate');
insert into documents (scheme_id, doc) values ('pmmvy', 'Child immunisation details');
insert into notes (scheme_id, note) values ('pmmvy', 'Not for women in regular central or state government or PSU jobs, or already receiving similar benefits under another law');
insert into notes (scheme_id, note) values ('pmmvy', 'Apply within 270 days of the child''s birth (per the myScheme page)');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pms_sc', 'Post-Matric Scholarship for Scheduled Caste Students', 'Central', 'Education', 'Monthly maintenance allowance (Rs 380 to Rs 1,200 for hostellers, Rs 230 to Rs 550 for day scholars) plus compulsory fees and other allowances.', 'https://scholarships.gov.in', 'https://transformingindia.mygov.in/scheme/post-matric-scholarship-for-scheduled-caste-students/', 'Uses the MyGov central scheme page (parental income cap Rs 2,50,000). A news report says the cap may be raised to Rs 4.5 lakh; that is proposed and not used here. Check for a notified change.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pms_sc', 0, 'occupation', '=', 'student');
insert into rules (scheme_id, grp, field, op, value) values ('pms_sc', 0, 'category', '=', 'SC');
insert into rules (scheme_id, grp, field, op, value) values ('pms_sc', 0, 'income', '<=', '250000');
insert into notes (scheme_id, note) values ('pms_sc', 'You must study a recognised post-matric course and not hold another scholarship or stipend');
insert into notes (scheme_id, note) values ('pms_sc', 'State versions list Aadhaar, caste and income certificates, marksheets and bank details');

insert into schemes (id, name, level, category, benefit, apply_url, source_url, verified_note, last_verified) values ('pmmy', 'PM MUDRA Yojana (PMMY)', 'Central', 'Business', 'Collateral-free loans for small non-farm businesses: Shishu (up to Rs 50,000), Kishor (up to Rs 5 lakh), Tarun (up to Rs 10 lakh) and Tarun Plus (up to Rs 20 lakh).', 'https://myscheme.gov.in/schemes/pmmy', 'https://myscheme.gov.in/schemes/pmmy', 'The myScheme page states no age, income, caste or gender rule. Documents listed are for Shishu loans. The Tarun Plus limit comes from a PIB document and should be re-checked.', '2026-12-15');
insert into rules (scheme_id, grp, field, op, value) values ('pmmy', 0, 'business_plan', '=', 'yes');
insert into documents (scheme_id, doc) values ('pmmy', 'Proof of identity');
insert into documents (scheme_id, doc) values ('pmmy', 'Proof of residence');
insert into documents (scheme_id, doc) values ('pmmy', 'Two recent photographs');
insert into documents (scheme_id, doc) values ('pmmy', 'Quotation for machinery or items to be bought');
insert into documents (scheme_id, doc) values ('pmmy', 'Supplier details');
insert into documents (scheme_id, doc) values ('pmmy', 'Business licence or registration documents (if any)');
insert into notes (scheme_id, note) values ('pmmy', 'For non-farm, non-corporate income-generating businesses only');
insert into notes (scheme_id, note) values ('pmmy', 'Not available to loan defaulters with an unsatisfactory credit record');

commit;
