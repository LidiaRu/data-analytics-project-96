
WITH last_paid_click AS (
    SELECT DISTINCT ON (visitor_id)
        visitor_id,
        visit_date,
        source AS utm_source,
        medium AS utm_medium,
        campaign AS utm_campaign,
        content AS utm_content
    FROM sessions
    WHERE medium IN (
        'cpc', 'cpm', 'cpa', 'youtube',
        'cpp', 'tg', 'social'
    )
    ORDER BY visitor_id, visit_date DESC
),
ads AS (
    SELECT
        campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        daily_spent
    FROM vk_ads
    UNION ALL
    SELECT
        campaign_date,
        utm_source,
        utm_medium,
        utm_campaign,
        utm_content,
        daily_spent
    FROM ya_ads),
costs AS (
    SELECT
        campaign_date::date AS visit_date,
        utm_source,
        utm_medium,
        utm_campaign,
        SUM(daily_spent) AS total_cost
    FROM ads
    GROUP BY 1, 2, 3, 4
),
aggregated AS (
    SELECT
        s.visit_date::date AS visit_date,
        COUNT(DISTINCT s.visitor_id) AS visitors_count,
        s.utm_source,
        s.utm_medium,
        s.utm_campaign,
        COUNT(l.lead_id) AS leads_count,
        COUNT(CASE
            WHEN l.status_id = 142 THEN 1
        END) AS purchases_count,
        SUM(CASE
            WHEN l.status_id = 142 THEN l.amount
        END) AS revenue
    FROM last_paid_click AS s
    LEFT JOIN leads AS l
        ON s.visitor_id = l.visitor_id
        AND s.visit_date <= l.created_at
    GROUP BY 1, 3, 4, 5)
SELECT
    a.visit_date,
    a.visitors_count,
    a.utm_source,
    a.utm_medium,
    a.utm_campaign,
    c.total_cost,
    a.leads_count,
    a.purchases_count,
    a.revenue
FROM aggregated AS a
LEFT JOIN costs AS c
    ON a.visit_date = c.visit_date
    AND a.utm_source = c.utm_source
    AND a.utm_medium = c.utm_medium
    AND a.utm_campaign = c.utm_campaign
ORDER BY
    a.revenue DESC NULLS LAST,
    a.visit_date ASC,
    a.visitors_count DESC,
    a.utm_source ASC,
    a.utm_medium ASC,
    a.utm_campaign ASC;
