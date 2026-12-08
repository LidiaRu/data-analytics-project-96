with last_paid_click as(select distinct on (v.visitor_id, l.lead_id)
v.visitor_id,
s.visit_date,
s.source AS utm_sourse,
s.medium AS utm_medium,
s.campaign AS utm_campaign,
l.lead_id,
l.created_at,
l.amount,
l.closing_reason,
l.status_id
from (select distinct visitor_id from sessions) as v
left join leads as l
on v.visitor_id=l.visitor_id
left join sessions as s
ON v.visitor_id = s.visitor_id
AND (l.created_at IS NULL OR s.visit_date <= l.created_at)
ORDER by v.visitor_id,
l.lead_id,
case when s.medium in ('cpc', 'cpm', 'cpa', 'youtube','cpp', 'tg', 'social') then 0 else 1
end,
s.visit_date desc)
select 
visitor_id,
visit_date,
utm_sourse,
utm_medium,
utm_campaign,
lead_id,
created_at,
amount,
case when closing_reason='successful_sale' then 'Успешная продажа'
WHEN closing_reason = 'not_realized' THEN 'Не реализовано'
WHEN closing_reason = 'in_progress' then 'В работе' end as closing_reason,
status_id
FROM last_paid_click
ORdeR by amount DESC NULLS LAST,
visit_date ASC,
utm_sourse ASC,
utm_medium ASC,
utm_campaign ASC;