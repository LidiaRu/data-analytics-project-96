-- Источник данных Tableau: модель Last Paid Click и расходы по рекламным меткам.
WITH last_paid_click AS (
    SELECT DISTINCT ON (v.visitor_id, l.lead_id)
        v.visitor_id, s.visit_date,
        s.source AS utm_source, s.medium AS utm_medium,
        s.campaign AS utm_campaign, s.content AS utm_content,
        l.lead_id, l.amount, l.status_id
    FROM (SELECT DISTINCT visitor_id FROM sessions) AS v
    LEFT JOIN leads AS l ON v.visitor_id = l.visitor_id
    LEFT JOIN sessions AS s ON v.visitor_id = s.visitor_id
        AND (l.created_at IS NULL OR s.visit_date <= l.created_at)
    ORDER BY v.visitor_id, l.lead_id,
        CASE WHEN s.medium IN ('cpc', 'cpm', 'cpa', 'youtube', 'cpp', 'tg', 'social')
            THEN 0 ELSE 1 END,
        s.visit_date DESC
),
ads AS (
    SELECT campaign_date, utm_source, utm_medium, utm_campaign, utm_content, daily_spent FROM vk_ads
    UNION ALL
    SELECT campaign_date, utm_source, utm_medium, utm_campaign, utm_content, daily_spent FROM ya_ads
),
clicks AS (
    SELECT DISTINCT visit_date::date AS visit_date, utm_source, utm_medium, utm_campaign, utm_content
    FROM last_paid_click
),
costs AS (
    SELECT c.visit_date, c.utm_source, c.utm_medium, c.utm_campaign,
        SUM(a.daily_spent) AS total_cost
    FROM clicks AS c
    LEFT JOIN ads AS a ON c.visit_date = a.campaign_date::date
        AND c.utm_source = a.utm_source AND c.utm_medium = a.utm_medium
        AND c.utm_campaign = a.utm_campaign AND c.utm_content = a.utm_content
    GROUP BY 1, 2, 3, 4
)
SELECT l.visit_date::date AS visit_date,
    COUNT(DISTINCT CASE WHEN l.visit_date IS NOT NULL THEN (l.visitor_id, l.visit_date) END) AS visitors_count,
    l.utm_source, l.utm_medium, l.utm_campaign, c.total_cost,
    COUNT(l.lead_id) AS leads_count,
    COUNT(CASE WHEN l.status_id = 142 THEN 1 END) AS purchases_count,
    SUM(CASE WHEN l.status_id = 142 THEN l.amount END) AS revenue
FROM last_paid_click AS l
LEFT JOIN costs AS c ON l.visit_date::date = c.visit_date
    AND l.utm_source = c.utm_source AND l.utm_medium = c.utm_medium
    AND l.utm_campaign = c.utm_campaign
GROUP BY 1, 3, 4, 5, 6
ORDER BY revenue DESC NULLS LAST, visit_date, visitors_count DESC, utm_source, utm_medium, utm_campaign;

-- Метрики рассчитаны в Tableau по суммам за выбранный период (01–30.06.2023).
-- CPU: SUM([total_cost]) / SUM([visitors_count])
-- CPL: SUM([total_cost]) / SUM([leads_count])
-- CPPU: SUM([total_cost]) / SUM([purchases_count])
-- ROI: (SUM([revenue]) - SUM([total_cost])) / SUM([total_cost]) * 100
-- CR в лид: SUM([leads_count]) / SUM([visitors_count]) * 100
-- CR в покупку: SUM([purchases_count]) / SUM([leads_count]) * 100
-- Презентация использует значения сводной таблицы Tableau. Дополнительные SQL не выполнялись.
