-- STEP 4 of 4 (recommended): self-test of the rule engine. Paste into Supabase -> SQL Editor -> Run.
-- If every case is right you will see:  NOTICE: All 13 test cases passed.
-- If something is wrong, the error message names the failing case.
-- These cases are also your evidence for "match accuracy on test cases" in the impact slide.

do $$
declare
  n int := 0;

  -- ids of the schemes with a given status for a profile
  eligible_ids text[];
  status_of text;
  res jsonb;
begin
  -- 1. Woman farmer in Maharashtra
  res := check_eligibility('{"age":45,"gender":"female","in_maharashtra":"yes","occupation":"farmer","income":120000,
        "owns_land":"yes","has_bank_account":"yes","family_pays_income_tax":"no","govt_employee_family":"no",
        "has_four_wheeler":"no","self_pays_income_tax":"no"}'::jsonb);
  select array_agg(e->>'id') into eligible_ids from jsonb_array_elements(res) e where e->>'status' = 'eligible';
  assert 'pm_kisan' = any(eligible_ids), 'case 1a: woman farmer should get PM-KISAN';       n := n + 1;
  assert 'ladki_bahin' = any(eligible_ids), 'case 1b: woman farmer should get Ladki Bahin'; n := n + 1;
  assert 'pmjjby' = any(eligible_ids), 'case 1c: should get PMJJBY';                         n := n + 1;
  select e->>'status' into status_of from jsonb_array_elements(res) e where e->>'id' = 'atal_pension_yojana';
  assert status_of = 'not_eligible', 'case 1d: age 45 is above the APY limit of 40';        n := n + 1;

  -- 2. A man must not get Ladki Bahin, and the reason must be recorded
  res := check_eligibility('{"age":30,"gender":"male","in_maharashtra":"yes"}'::jsonb);
  select e->>'status' into status_of from jsonb_array_elements(res) e where e->>'id' = 'ladki_bahin';
  assert status_of = 'not_eligible', 'case 2: a man should not match Ladki Bahin';           n := n + 1;

  -- 3. Income above the cap
  res := check_eligibility('{"age":30,"gender":"female","in_maharashtra":"yes","income":300000}'::jsonb);
  select e->>'status' into status_of from jsonb_array_elements(res) e where e->>'id' = 'ladki_bahin';
  assert status_of = 'not_eligible', 'case 3: income 3 lakh is above the Ladki Bahin cap';   n := n + 1;

  -- 4. SC student
  res := check_eligibility('{"age":20,"gender":"male","in_maharashtra":"yes","occupation":"student","category":"SC",
        "income":200000,"has_bank_account":"yes"}'::jsonb);
  select array_agg(e->>'id') into eligible_ids from jsonb_array_elements(res) e where e->>'status' = 'eligible';
  assert 'pms_sc' = any(eligible_ids), 'case 4a: SC student should get the SC post-matric scholarship';                n := n + 1;
  assert 'shahu_maharaj_fee_scholarship' = any(eligible_ids), 'case 4b: student should get the fee scholarship';       n := n + 1;

  -- 5. Alternatives (OR): Shravan Bal passes with BPL or low income
  select e->>'status' into status_of from jsonb_array_elements(check_eligibility('{"age":70,"in_maharashtra":"yes","is_bpl":"yes","income":90000}'::jsonb)) e where e->>'id' = 'shravan_bal_pension';
  assert status_of = 'eligible', 'case 5a: BPL senior should be eligible';                   n := n + 1;
  select e->>'status' into status_of from jsonb_array_elements(check_eligibility('{"age":70,"in_maharashtra":"yes","is_bpl":"no","income":90000}'::jsonb)) e where e->>'id' = 'shravan_bal_pension';
  assert status_of = 'not_eligible', 'case 5b: non-BPL with income 90000 should not be eligible'; n := n + 1;

  -- 6. Ration card list
  select e->>'status' into status_of from jsonb_array_elements(check_eligibility('{"in_maharashtra":"yes","ration_card":"yellow"}'::jsonb)) e where e->>'id' = 'mjpjay';
  assert status_of = 'eligible', 'case 6a: yellow card should get MJPJAY';                  n := n + 1;
  select e->>'status' into status_of from jsonb_array_elements(check_eligibility('{"in_maharashtra":"yes","ration_card":"white"}'::jsonb)) e where e->>'id' = 'mjpjay';
  assert status_of = 'not_eligible', 'case 6b: white card should not get MJPJAY';           n := n + 1;

  -- 7. Empty profile: nothing eligible, nothing rejected (unknown is never a rejection)
  res := check_eligibility('{}'::jsonb);
  assert not exists (select 1 from jsonb_array_elements(res) e where e->>'status' <> 'maybe'),
         'case 7: with no answers every scheme should be "maybe"';                         n := n + 1;

  raise notice 'All % test cases passed.', n;
end $$;
