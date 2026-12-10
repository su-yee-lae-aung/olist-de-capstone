---Running revenue per seller
---Question-3: For each seller, show how their revenue adds up over time, order by order. The running total starts again for each seller.

select seller_id,
order_purchase_timestamp,
oi.order_id,price,
sum(price) over (
    partition by seller_id 
    order by order_purchase_timestamp, item.order_id, order_item_id ) as running_revenue
from order_items oi
join orders o
on o.order_id = oi.order_id
order by seller_id, order_purchase_timestamp

---Share of money by payment type
---Question-4: What percentage of all money paid came from each payment type? Get the grand total with SUM(…) OVER (), not a subquery. Round to 1 decimal.

select payment_type,
sum(payment_value) as total_payment_value,
round(
100.0 * sum(payment_value) / sum(sum(payment_value)) over (), 1) as percentage_share
from order_payments
group by payment_type
order by total_payment_value desc;

---Question-5 · Items priced above their category average
---Question: Find the order items whose price is higher than the average price in their product category. Use AVG(price) OVER (PARTITION BY category). Leave out products with no category.

with category_item_prices as (
select 
oi.order_id,
oi.order_item_id,
oi.product_id,
p.product_category_name,
oi.price,
avg(oi.price) over (
      partition by p.product_category_name
) as avg_category_price
from order_items oi
join products p
on oi.product_id = p.product_id
where p.product_category_name is not null
)
select 
order_id,
order_item_id,
product_id,
product_category_name,
price,
round(avg_category_price, 2) as avg_category_price
from category_item_prices
where price > avg_category_price
order by product_category_name, price desc











