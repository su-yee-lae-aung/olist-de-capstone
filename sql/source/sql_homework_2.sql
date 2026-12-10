--Q1.Revenue (SUM of price) by customer_state for delivered orders. Top 10 states.
select c.customer_state, 
sum(oi.price) as total_revenue, 
o.order_status
from orders o
join order_items oi on o.order_id = oi.order_id
join customers c on o.customer_id = c.customer_id
where o.order_status = 'delivered'
group by customer_state, o.order_status
order by total_revenue desc
limit 10


--Q2.How many orders have no review at all? (anti-join)


select count (distinct(o.order_id)) as total_orders
from orders o
left join order_reviews r on r.order_id = o.order_id
where r.order_id is null


--Q3: Top 10 product categories in English by items sold. Why LEFT JOIN to the translation?


select t.product_category_name_english,
       count (o.order_item_id) as items_sold
from products p 
left join order_items o on o.product_id = p.product_id
left join category_translation t on t.product_category_name = p.product_category_name 
group by t.product_category_name_english
order by items_sold desc
limit 10


--Q4. What share of order items were sold by a seller in the same state as the customer?



select  round(count(*) filter (where c.customer_state = s.seller_state)*100 / 
              count(*) ,2 ) as same_state_items_share  
from order_items oi
left join orders o on o.order_id = oi.order_id
left join customers c on c.customer_id = o.customer_id
left join sellers s on s.seller_id = oi.seller_id



--Q5. For 5 orders, show item revenue and payment total side by side — without fan-out.

with item_revenue as ( select order_id ,
					   sum(price) as item_revenue
                       from order_items
                       group by order_id ),
item_payment as ( select order_id ,
				  sum(payment_value) as item_payment
                  from order_payments
                  group by order_id )
select r.order_id, 
       r.item_revenue,
       p.item_payment
from item_revenue r
left join item_payment p on p.order_id = r.order_id 
order by r.order_id
limit 5



--Q6. Find orders where payments differ from price + freight by more than 1.00.

with item_totals as (select order_id,
                     sum(price + freight_value) as total_price_freight
                     from order_items
                     group by order_id),
payment_totals as ( select order_id,
                    sum(payment_value) as total_payments
                    from order_payments
                    group by order_id)
select
    i.order_id,
    i.total_price_freight,
    p.total_payments
from item_totals i
join payment_totals p on i.order_id = p.order_id
where abs(round((i.total_price_freight - p.total_payments),2 ) >1.00
order by i.order_id


