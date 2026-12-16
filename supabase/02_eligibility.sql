-- STEP 2 of 4: the rule engine. Paste into Supabase -> SQL Editor -> Run.
--
-- check_eligibility(profile) is the "rule engine in the database" from the slides.
-- The AI never decides eligibility: it only helps fill the profile.
--
-- Input : a JSON object such as {"age": 45, "gender": "female", "income": 120000}
--         A missing or empty key means "unknown" (never a rejection).
-- Output: a JSON array, one object per scheme, sorted eligible -> maybe -> not_eligible:
--         scheme details + status + the result (pass / fail / unknown) of every rule
--         + documents + "also check" notes.

create or replace function check_eligibility(p_profile jsonb)
returns jsonb
language sql
stable
as $$
with prof as (
  select key as field, value
  from jsonb_each_text(coalesce(p_profile, '{}'::jsonb))
  where value is not null and value <> ''
),
rr as (                                   -- result of every single rule
  select r.scheme_id, r.id as rule_id, r.grp, r.field, r.op,
         r.value as required, p.value as actual,
         case
           when p.value is null then 'unknown'
           when r.op in ('>=', '<=') and p.value !~ '^-?[0-9]+(\.[0-9]+)?$' then 'unknown'
           when r.op = '>=' then case when p.value::numeric >= r.value::numeric then 'pass' else 'fail' end
           when r.op = '<=' then case when p.value::numeric <= r.value::numeric then 'pass' else 'fail' end
           when r.op = '='  then case when p.value = r.value then 'pass' else 'fail' end
           when r.op = 'IN' then case when p.value = any (string_to_array(r.value, ',')) then 'pass' else 'fail' end
         end as result
  from rules r
  left join prof p on p.field = r.field
),
gr as (                                   -- groups of alternatives (OR)
  select scheme_id, grp,
         max(case when result = 'pass'    then 1 else 0 end) as any_pass,
         max(case when result = 'unknown' then 1 else 0 end) as any_unknown
  from rr
  where grp > 0
  group by scheme_id, grp
),
st as (                                   -- verdict per scheme
  select s.id as scheme_id,
         (select count(*) from rr where rr.scheme_id = s.id and rr.grp = 0 and rr.result = 'fail')
         + (select count(*) from gr where gr.scheme_id = s.id and gr.any_pass = 0 and gr.any_unknown = 0) as fails,
         (select count(*) from rr where rr.scheme_id = s.id and rr.grp = 0 and rr.result = 'unknown')
         + (select count(*) from gr where gr.scheme_id = s.id and gr.any_pass = 0 and gr.any_unknown = 1) as unknowns
  from schemes s
)
select coalesce(jsonb_agg(t.item order by t.sort_order, t.fails, t.name), '[]'::jsonb)
from (
  select
    jsonb_build_object(
      'id', s.id,
      'name', s.name,
      'level', s.level,
      'category', s.category,
      'benefit', s.benefit,
      'apply_url', s.apply_url,
      'source_url', s.source_url,
      'verified_note', s.verified_note,
      'last_verified', s.last_verified,
      'status', case when st.fails > 0 then 'not_eligible'
                     when st.unknowns > 0 then 'maybe'
                     else 'eligible' end,
      'fails', st.fails,
      'unknowns', st.unknowns,
      'rules', coalesce((
          select jsonb_agg(jsonb_build_object(
                   'field', rr.field, 'op', rr.op, 'required', rr.required,
                   'actual', rr.actual, 'result', rr.result, 'grp', rr.grp)
                 order by rr.grp, rr.rule_id)
          from rr where rr.scheme_id = s.id), '[]'::jsonb),
      'documents', coalesce((select jsonb_agg(d.doc order by d.id) from documents d where d.scheme_id = s.id), '[]'::jsonb),
      'notes',     coalesce((select jsonb_agg(n.note order by n.id) from notes n where n.scheme_id = s.id), '[]'::jsonb)
    ) as item,
    case when st.fails > 0 then 2 when st.unknowns > 0 then 1 else 0 end as sort_order,
    st.fails as fails,
    s.name as name
  from schemes s
  join st on st.scheme_id = s.id
) t;
$$;

grant execute on function check_eligibility(jsonb) to anon, authenticated;
