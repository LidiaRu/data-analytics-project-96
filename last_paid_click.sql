

WITH last_paid_click AS (
    SELECT DISTINCT ON (visitor_id)
        visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign
    FROM sessions
    WHERE medium IN ('cpc', 'cpm', 'cpa', 'youtube','cpp', 'tg', 'social')
    ORDER BY
visitor_id,
visit_date DESC)
SELECT
    s.visitor_id,
    s.visit_date,
    s.utm_source,
    s.utm_medium,
    s.utm_campaign,
    l.lead_id,
    l.created_at,
    l.amount,
    case WHEN l.closing_reason = 'successful_sale' THEN 'Успешная продажа'
WHEN l.closing_reason = 'not_realized' THEN 'Не реализовано'
WHEN l.closing_reason = 'in_progress' THEN 'В работе'
    END AS closing_reason,
    l.status_id
FROM last_paid_click AS s
LEFT JOIN leads AS l
    ON s.visitor_id = l.visitor_id
    AND s.visit_date <= l.created_at
ORDER BY
    l.amount DESC NULLS LAST,
    s.visit_date ASC,
    s.utm_source ASC,
    s.utm_medium ASC,
    s.utm_campaign ASC;

