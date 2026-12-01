-- 1. total revenue 
select round(sum(p.payment_value),2) as total_revenue
from payments p


-- 2. revenue over months spanning 3 years
select
    year(o.order_purchase_timestamp) as purchase_year, -- our dataset spans 3 years, month 10 alone is vague
    datename(month,(o.order_purchase_timestamp)) as purchase_month,
    sum(i.price) as revenue
from orders o join items i
on o.order_id = i.order_id
group by 
year(o.order_purchase_timestamp),
month(o.order_purchase_timestamp),
datename(month,(o.order_purchase_timestamp))
order by 
purchase_year, 
month(o.order_purchase_timestamp)
    

-- 3. average rating and rating count per category

-- the highest-rated category doesn't necessarily mean it's better
-- it also depends on how many customers rated it

WITH category_reviews AS (
    SELECT DISTINCT
        p.product_category_name,
        r.review_id,
        r.review_score
    FROM products p
    JOIN items i
        ON p.product_id = i.product_id
    JOIN reviews r
        ON i.order_id = r.order_id
    WHERE r.review_score IS NOT NULL
),
category_stats AS (
    SELECT
        product_category_name,
        AVG(CAST(review_score AS DECIMAL(10,2))) AS avg_rating,
        COUNT(*) AS rating_count
    FROM category_reviews
    GROUP BY product_category_name
),
overall_stats AS (
    SELECT
        AVG(CAST(review_score AS DECIMAL(10,2))) AS overall_avg
    FROM (
        SELECT DISTINCT review_id, review_score
        FROM category_reviews
    ) r
)

-- there's actually an intesersting formula known as "The Bayesian Rating" or "Weighted Rating"
-- it looks like this: 

SELECT TOP 10
    cs.product_category_name,
    cs.avg_rating,
    cs.rating_count,
    CAST(
        (
            (cs.rating_count * cs.avg_rating) +
            (50 * os.overall_avg)
        ) / (cs.rating_count + 50)
        AS DECIMAL(10,3)
    ) AS bayesian_rating
FROM category_stats cs
CROSS JOIN overall_stats os
ORDER BY bayesian_rating DESC

-- we see that a category like "portateis_casa_forno_e_cafe" with an average rating of 4.29 
-- is ranked higher than "livros_importados" with an average rating of 4.32 
-- because more customers reviewed it, making its Bayesian rating actually higher (4.219 > 4.217)



-- 4. sellers distribution by city 
select 
    s.seller_city,
    count(s.seller_id) as count_of_sellers
from sellers s
group by s.seller_city
order by count_of_sellers desc



-- 5. top 10 sellers by items sold and revenue made
select top 10
    i.seller_id,
    count(*) as items_sold,
    round(sum(i.price), 2) as revenue_made
from items i
group by i.seller_id
order by items_sold desc;

-- we see that sellers who sold more items haven't necessarily made more revenue,
-- one seller can sell a lot of cheaper items making less revenue that one who sells few but more expensive ones



-- 6. what payment method is the most popular?
select 
    p.payment_type as payment_method, 
    count(p.payment_type) as number_of_payments,
    sum(p.payment_value) as amount,
   cast(
    round(count(*) * 100.0 / sum(count(*)) OVER (), 2) as decimal(5,2)) as percentage_of_total
from payments p
where p.payment_type <> 'not_defined' --there's an undefied payment method with 3 payers, the amount is insignificant enough to ingore
group by p.payment_type
order by number_of_payments desc


-- 7. which 10 categories are contributing the highest revenue?
select 
    tr.product_category_name_english,
    sq.total_revenue
from (
    select top 10
    p.product_category_name,
    round(sum(i.price), 2) as total_revenue
    from items i 
    join products p
    on i.product_id = p.product_id
    group by p.product_category_name
    order by total_revenue desc
    ) sq
join product_category_name_translation tr
on sq.product_category_name = tr.product_category_name
order by sq.total_revenue desc


-- products <-> items on product_id
-- translation <-> products on product_category_name



-- 8. what percentage of orders failed? 
select 
    cast
    (
        (count(case when order_status in ('canceled', 'unavailable') then 1 end ) * 100.0  / count(*)) as decimal(5,2)
    ) as failed_orders_pct 
from orders o 

-- 1.24% is a pretty good percentage for e-commerce.


-- 9. seller revenue by city
select top 10
    s.seller_city,
    round(sum(i.price), 2) as seller_revenue
from sellers s join items i
on s.seller_id = i.seller_id
group by s.seller_city
order by seller_revenue desc

-- we have a very interesting finding here:
-- Sao Paulo alone had made more revenue than the next 4 cities combined!
-- and nearly 4.3x the next city, Ibitinga.


-- 10. customer revenue by city
select
    c.customer_city,
    round(sum(i.price), 2) as customer_revenue
from orders o
join customers c
    on o.customer_id = c.customer_id
join items i
on o.order_id = i.order_id
group by c.customer_city
order by customer_revenue desc

-- Sao Paulo still heavily dominates the top with ~1.9x the revenue as the second city, Rio de Janeiro
-- interestigly, Ibitinga is not 2nd this time. In fact, it's nowhere in the top 10!



-- 11. Let's take these findings further 
-- Why is Ibitinga so high in selling revenue but nowhere near as high in buying revenue?
-- let's investigate how many orders of what Ibitinga sells come from outside cities.

SELECT
    s.seller_city,
    COUNT(DISTINCT i.order_id) AS total_orders,
    COUNT(DISTINCT 
    CASE
        WHEN c.customer_city <> s.seller_city
        THEN i.order_id
    END) AS external_orders,
    ROUND(
        COUNT(DISTINCT CASE
            WHEN c.customer_city <> s.seller_city
            THEN i.order_id
        END) * 100.0 /
        COUNT(DISTINCT i.order_id),
        2
    ) AS external_order_percentage
FROM sellers s JOIN items i
    ON s.seller_id = i.seller_id
JOIN orders o
    ON i.order_id = o.order_id
JOIN customers c
    ON o.customer_id = c.customer_id
WHERE s.seller_city = 'ibitinga'
GROUP BY s.seller_city

-- 99.98% of the orders inside Ibitings come from customers outside it.
-- this suggests that its marketplace activity is driven by sellers
-- serving a geographically distributed customer base rather than local demand.