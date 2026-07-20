-- brand clustering analysis
-- myntra-style e-commerce revenue analytics

-- goal: figure out which brands get bought together more than chance
-- would predict, so the site can promote brand B to someone who's
-- already shown interest in brand A.

-- ============================================================
-- 1. one row per order, per distinct brand in that order
-- ============================================================
-- raw data is at the product-line level, same brand can appear more
-- than once in an order (multiple items of that brand) - DISTINCT
-- collapses that down to "was this brand in the order at all"
CREATE TABLE order_brand_presence AS
SELECT DISTINCT
    order_id,
    customer_id,
    brand
FROM raw_transactions;

-- ============================================================
-- 2. how many distinct brands does a typical order contain?
-- ============================================================
SELECT
    brand_count,
    COUNT(*) AS n_orders
FROM (
    SELECT order_id, COUNT(DISTINCT brand) AS brand_count
    FROM order_brand_presence
    GROUP BY order_id
) t
GROUP BY brand_count
ORDER BY brand_count;

-- most orders have 2+ brands in them, which is what makes this
-- analysis possible in the first place - can't find co-purchase
-- patterns in orders that only ever have one brand


-- ============================================================
-- 3. raw brand pair co-occurrence counts
-- ============================================================
-- self-join on order_id to get every pair of brands that showed up
-- together in the same order. a < b avoids counting each pair twice
-- and avoids pairing a brand with itself
CREATE TABLE brand_pair_cooccurrence AS
SELECT
    a.brand AS brand_a,
    b.brand AS brand_b,
    COUNT(DISTINCT a.order_id) AS orders_together
FROM order_brand_presence a
JOIN order_brand_presence b
    ON a.order_id = b.order_id
    AND a.brand < b.brand
GROUP BY a.brand, b.brand
ORDER BY orders_together DESC;

SELECT * FROM brand_pair_cooccurrence LIMIT 20;

-- note: raw co-occurrence counts here are misleading on their own -
-- two brands that are just individually popular will co-occur a lot
-- even with zero real relationship between them. that's exactly why
-- the actual modeling step uses logistic regression instead of these
-- raw counts - it controls for how popular each brand already is and
-- isolates the real lift from one brand's presence predicting another
