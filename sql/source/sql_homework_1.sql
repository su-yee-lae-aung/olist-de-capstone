--Q1. How many customers are there in each state?

select count(*) as customers,customer_state
from customers
group by customer_state
order by customers desc
limit 5

--Q2.How many distinct real customers (customer_unique_id) are there?

select count(distinct customer_unique_id) as distinct_customers
FROM customers

--Q3. Which payment_type is used most, and what is its total payment_value?

select payment_type,count(*) as payment_count,sum(payment_value) as total_payment_value
from order_payments
group by payment_type
order by payment_count desc

--Q4. How many reviews are there for each review_score (1 to 5)? What is the overall average score?

select review_score,
count(*) as review_count
from order_reviews
group by review_score 
order by review_score

select round(avg(review_score),2) as overall_average_score
from order_reviews

--Q5. Sellers by state: which states have more than 50 sellers?

select 
seller_state,
count(*) as seller_count
from sellers 
group by seller_state
having count(*) > 50
order by seller_count desc


--Q6. Average price and freight per order item, rounded to 2 decimals.

select 
round(avg(price),2) as average_price,
round(avg(freight_value),2) as average_freight,
order_item_id
from order_items
group by order_item_id



