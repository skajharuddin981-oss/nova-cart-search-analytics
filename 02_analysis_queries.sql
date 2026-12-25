-- ============================================================
-- NovaCart Search Analytics | Step 2: Analysis queries
-- Database: nova_cart_project
-- ============================================================
USE nova_cart_project;

-- Q1. Overall funnel and revenue (KPIs)
SELECT
    SUM(impressions)  AS total_impressions,
    SUM(clicks)       AS total_clicks,
    SUM(add_to_carts) AS total_add_to_carts,
    SUM(orders)       AS total_orders,
    SUM(revenue)      AS total_revenue
FROM search_product_performance;

-- Q2. Revenue and orders by category
SELECT
    category,
    SUM(impressions) AS total_impressions,
    SUM(orders)      AS total_orders,
    SUM(revenue)     AS total_revenue
FROM search_product_performance
GROUP BY category
ORDER BY total_revenue DESC;

-- Q3. CTR, conversion rate, AOV and revenue per impression by category
SELECT
    category,
    ROUND(SUM(clicks) / SUM(impressions) * 100, 2) AS ctr_percent,
    ROUND(SUM(orders) / SUM(impressions) * 100, 2) AS conversion_rate_percent,
    ROUND(SUM(revenue) / SUM(orders), 2)           AS aov,
    ROUND(SUM(revenue) / SUM(impressions), 2)      AS revenue_per_impression
FROM search_product_performance
GROUP BY category
ORDER BY revenue_per_impression DESC;

-- Q4. Top 10 products by revenue
SELECT
    product_id, product_name, brand, category,
    SUM(impressions)                                    AS total_impressions,
    SUM(orders)                                         AS total_orders,
    ROUND(SUM(revenue), 2)                              AS total_revenue,
    ROUND(SUM(orders) / SUM(impressions) * 100, 2)      AS conversion_rate_percent
FROM search_product_performance
GROUP BY product_id, product_name, brand, category
ORDER BY total_revenue DESC
LIMIT 10;

-- Q5. Keyword performance (orders per 100 searches)
SELECT
    se.search_keyword,
    COUNT(DISTINCT se.search_id)                                        AS total_searches,
    SUM(sp.orders)                                                      AS total_orders,
    ROUND(SUM(sp.revenue), 2)                                           AS total_revenue,
    ROUND(SUM(sp.orders) / COUNT(DISTINCT se.search_id) * 100, 2)       AS orders_per_100_searches
FROM search_events se
JOIN search_product_performance sp
    ON se.search_id = sp.search_id
GROUP BY se.search_keyword
ORDER BY orders_per_100_searches DESC;

-- Q6. Device performance
SELECT
    se.device_type,
    COUNT(DISTINCT se.search_id)                                        AS total_searches,
    SUM(sp.orders)                                                      AS total_orders,
    ROUND(SUM(sp.revenue), 2)                                           AS total_revenue,
    ROUND(SUM(sp.orders) / COUNT(DISTINCT se.search_id) * 100, 2)       AS orders_per_100_searches,
    ROUND(SUM(sp.revenue) / COUNT(DISTINCT se.search_id), 2)            AS revenue_per_search
FROM search_events se
JOIN search_product_performance sp
    ON se.search_id = sp.search_id
GROUP BY se.device_type
ORDER BY total_revenue DESC;

-- Q7. Assortment gap: do we sell what budget searchers want?
-- Q7a. Cheapest laptop and cheapest smartphone in the catalogue
SELECT MIN(product_price) AS cheapest_laptop
FROM product_master
WHERE category = 'Laptops';

SELECT MIN(product_price) AS cheapest_smartphone
FROM product_master
WHERE category = 'Smartphones';

-- Q7b. For "laptop under 50000": how many products shown are over budget?
SELECT
    COUNT(*) AS total_rows_shown,
    SUM(CASE WHEN pm.product_price > 50000 THEN 1 ELSE 0 END) AS above_budget_rows,
    ROUND(SUM(CASE WHEN pm.product_price > 50000 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pct_above_budget
FROM search_events se
JOIN search_product_performance sp ON se.search_id  = sp.search_id
JOIN product_master pm             ON sp.product_id = pm.product_id
WHERE se.search_keyword = 'laptop under 50000';

-- Q7c. Same check for "5g phone under 30000"
SELECT
    COUNT(*) AS total_rows_shown,
    SUM(CASE WHEN pm.product_price > 30000 THEN 1 ELSE 0 END) AS above_budget_rows,
    ROUND(SUM(CASE WHEN pm.product_price > 30000 THEN 1 ELSE 0 END) / COUNT(*) * 100, 1) AS pct_above_budget
FROM search_events se
JOIN search_product_performance sp ON se.search_id  = sp.search_id
JOIN product_master pm             ON sp.product_id = pm.product_id
WHERE se.search_keyword = '5g phone under 30000';

-- Q8. Monthly trend
SELECT
    MONTH(se.search_date)                                               AS month_number,
    MONTHNAME(se.search_date)                                           AS month_name,
    COUNT(DISTINCT se.search_id)                                        AS total_searches,
    SUM(sp.orders)                                                      AS total_orders,
    ROUND(SUM(sp.revenue), 2)                                           AS total_revenue,
    ROUND(SUM(sp.orders) / COUNT(DISTINCT se.search_id) * 100, 2)       AS orders_per_100_searches
FROM search_events se
JOIN search_product_performance sp
    ON se.search_id = sp.search_id
GROUP BY MONTH(se.search_date), MONTHNAME(se.search_date)
ORDER BY month_number ASC;

-- Q9. Order status breakdown (cancelled and returned orders)
SELECT
    order_status,
    COUNT(*)                                                    AS number_of_orders,
    ROUND(COUNT(*) / (SELECT COUNT(*) FROM orders) * 100, 1)    AS percentage_of_orders,
    ROUND(SUM(order_quantity * selling_price), 2)               AS total_order_value,
    ROUND(SUM(revenue), 2)                                      AS total_recorded_revenue
FROM orders
GROUP BY order_status
ORDER BY total_order_value DESC;

-- Q10. Products with zero orders that still take many impressions
SELECT
    product_id, product_name, brand, category,
    SUM(impressions) AS total_impressions,
    SUM(clicks)      AS total_clicks,
    SUM(orders)      AS total_orders
FROM search_product_performance
GROUP BY product_id, product_name, brand, category
HAVING SUM(orders) = 0
ORDER BY total_impressions DESC
LIMIT 10;
