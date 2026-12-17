USE E_Commerce_Project;

select * from customers limit 10;
select * from order_items limit 10;
select * from orders limit 10;
select * from products limit 10;

-- 1. What is our total revenue so far?
select sum(oi.quantity*oi.unit_price) as total_revenue
from order_items as oi
join orders as o
  on o.order_id = oi.order_id
where o.order_status <> 'Cancelled';

 -- 2. How many total orders have we received?
 
 select count(*) as Total_orders 
 from orders;
 
 -- 3. How many total customers do we have?
 
 select count(customer_id) as Total_customers
 from customers;
 
 -- 4. How many total products do we sell?
 
 select count(product_id) as Total_products
 from products;
 
 -- 5. What is the average amount a customer spends per order?
 
 select round(sum(oi.quantity*oi.unit_price)/count(distinct o.order_id),2) as Average_order_value
from order_items as oi
join orders as o on o.order_id = oi.order_id
where o.order_status <> 'Cancelled';
 
 -- 6.What are the top 5 best-selling products?
 
 select p.product_name, sum(oi.quantity) as total_qty
 from products as p
 inner join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by p.product_id, p.product_name
 order by total_qty desc
 limit 5;
 
 -- 7.Which category is generating the most revenue?
 
 select p.category, sum(oi.quantity*oi.unit_price) as total_revenue
 from products as p
 join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by p.category
 order by total_revenue desc
 limit 1;
 
 -- 8.Who are our top 5 most valuable customers?
 
select c.customer_name, sum(oi.quantity*oi.unit_price) as revenue
from customers as c
join orders as o
on  c.customer_id=o.customer_id
join order_items as oi
on oi.order_id=o.order_id
where o.order_status <> 'Cancelled'
group by c.customer_id, c.customer_name
order by revenue desc
limit 5;

-- 9.How has our revenue trended month by month?

select date_format(o.order_date, '%Y-%m') as month, sum(oi.quantity*oi.unit_price) as revenue
from orders as o
join order_items as oi
on o.order_id=oi.order_Id
where o.order_status <> 'Cancelled'
group by month
order by month;

-- 10. Which city is generating the most sales?

select c.city, sum(oi.quantity*oi.unit_price) as revenue
from customers as c
join orders as o
on c.customer_id=o.customer_id
join order_items as oi
on oi.order_id=o.order_id
where o.order_status <> 'Cancelled'
group by city
order by revenue desc
limit 1;

-- 11. Which customers purchase repeatedly?

select customer_id, count(order_id) as total_orders
from orders
where order_status <> 'Cancelled'
group by customer_id
having count(order_id)>1
order by total_orders desc;

-- 12. Which customers have never placed an order?

select c.customer_id, c.customer_name
from customers as c
left join orders as o
on c.customer_id=o.customer_id
where order_id is null;

-- 13. Which customers have been inactive in the last 90 days?

select c.customer_id, c.customer_name, max(o.order_date) as last_order
from customers as c
left join orders as o
  on c.customer_id = o.customer_id and o.order_status <> 'Cancelled'
group by c.customer_id, c.customer_name
having max(o.order_date) < date_sub((select max(order_date) from orders), interval 90 day)
    or max(o.order_date) is null
order by last_order;
 
 -- 14.What is the best-selling category?
 
 select p.category, sum(oi.quantity) as total_qty
 from products as p
 join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by category
 order by total_qty desc
 limit 1;
 
 -- 15. Which product generates the highest revenue?
 
 select p.product_id, p.product_name, sum(oi.quantity*oi.unit_price) as revenue
 from products as p
 join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by p.product_id, p.product_name
 order by revenue desc
 limit 1;
 
 -- 16. Which product generates the lowest revenue?
 
 select p.product_id, p.product_name, sum(oi.quantity*oi.unit_price) as revenue
 from products as p
 join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by p.product_id, p.product_name
 order by revenue asc
 limit 1;
 
 -- 17. On average, how many products are bought per order?
 
 select round(avg(product_count),2) as avg_product_count
from (
  select o.order_id, sum(oi.quantity) as product_count
  from order_items as oi
  join orders as o on o.order_id = oi.order_id
  where o.order_status <> 'Cancelled'
  group by o.order_id
) as p_count;
 
 -- 18. Which orders are worth more than 10,000?
 
 select o.order_id, sum(oi.quantity*oi.unit_price) as revenue
from order_items as oi
join orders as o on o.order_id = oi.order_id
where o.order_status <> 'Cancelled'
group by o.order_id
having revenue > 10000
order by revenue desc;
 
 -- 19.Which customers have the highest average order value?
 
 select c.customer_name,c.customer_id, 
 round((sum(oi.quantity*oi.unit_price)/count(distinct oi.order_id)),2) as AOV
 from customers as c
 join orders as o
 on c.customer_id=o.customer_id
 join order_items as oi
 on o.order_id=oi.order_id
 where o.order_status <> 'Cancelled'
 group by c.customer_name, c.customer_id
 order by AOV desc
 limit 10;
 
 -- 20. What are the top 3 cities by revenue?
 
select c.city, sum(oi.quantity*oi.unit_price) as revenue
from customers as c
join orders as o
on c.customer_id=o.customer_id
join order_items as oi
on o.order_id=oi.order_id
where o.order_status <> 'Cancelled'
group by c.city
order by revenue desc
limit 3;

-- 21. How are customers ranked based on revenue? 

	 select customer_name, customer_id, revenue,
	 rank() over( order by revenue desc) as revenue_rank
	 from
	 (
	 select c.customer_name, c.customer_id, sum(oi.quantity*oi.unit_price) as revenue
	 from customers as c
	 join orders as o
	 on c.customer_id=o.customer_id
	 join order_items as oi
	 on o.order_id=oi.order_id
     where o.order_status <> 'Cancelled'
	 group by c.customer_name, c.customer_id
	 ) as rnk_revenue
	 order by revenue_rank;
 
 -- 22. What is the top-selling product in each category?
 
 with cte as (
 select p.product_name, p.category, sum(oi.quantity) as total_qty
 from products as p
 join order_items as oi
 on p.product_id=oi.product_id
 join orders as o on o.order_id = oi.order_id
 where o.order_status <> 'Cancelled'
 group by p.product_id, p.product_name, p.category) 
 
 select product_name, category, total_qty
 from ( select * , 
 row_number() over( partition by category order by total_qty desc) as rnk_qty
 from cte) as t
 where rnk_qty=1;
 
 -- 23. How has our revenue accumulated over time — running total?
 
 with daily_sales_revenue as(
 select o.order_date, sum( oi.quantity*oi.unit_price) as daily_revenue
 from orders as o
 join order_items as oi
 on o.order_id=oi.order_id
 where o.order_status <> 'Cancelled'
 group by o.order_date)
 
 select order_date, daily_revenue,
 sum(daily_revenue) over(order by order_date ) as running_revenue
  from daily_sales_revenue
  order by order_date
  limit 10;
  
  -- 24. When was each customer's previous order placed?
  
select customer_id, order_id, order_date,
lag(order_date) over (partition by customer_id order by order_date) as previous_order_date
from orders
group by customer_id, order_id, order_date
limit 10; 
 
 -- 25. When was each customer's next order placed, if any?
 
 select customer_id, order_id, order_date,
lead(order_date) over (partition by customer_id order by order_date)  as next_order_date
from orders
group by customer_id, order_id, order_date
limit 10;

-- 26. How many days are there between a customer's consecutive orders?

select customer_id, order_date,
	datediff(order_date, lag(order_date) over(partition by customer_id order by order_date)) 
    as diff_between_orders
from orders
order by  customer_id, order_date
limit 10;
 
 -- 27. Who are the top 3 customers by revenue?
 
 with customer_rev as (
	select o.customer_id, sum(oi.quantity*oi.unit_price) as total_rev
    from orders as o
    join order_items as oi
    on o.order_id=oi.order_id
    where o.order_status <> 'Cancelled'
    group by o.customer_id
    )
   
   select customer_id, total_rev, rev_rnk
   from( select* , dense_rank() over( order by total_rev desc) as rev_rnk 
   from customer_rev) as rnk
  where rev_rnk<=3;
  
  -- 28. What percentage does each product contribute to total revenue?
  
 with product_rev as (
 select p.product_name, sum(oi.quantity*oi.unit_price) as total_rev
  from products as p
  join order_items as oi
  on p.product_id=oi.product_id
  join orders as o on o.order_id = oi.order_id
  where o.order_status <> 'Cancelled'
  group by p.product_id, p.product_name)
  
  select product_name, total_rev,
  total_rev*100/sum(total_rev) over() as revenue_percentage
  from product_rev
  order by revenue_percentage desc
  limit 10;
  
  -- 29. What is the month-over-month revenue growth?
  
  with monthly_rev as
  (select  date_format(o.order_date, '%Y-%m') as month,
  sum(oi.quantity*oi.unit_price) as total_revenue
  from orders as o
  join order_items as oi
  on o.order_id=oi.order_id
  where o.order_status <> 'Cancelled'
  group by month
  )
  
  select month, total_revenue,
	round(lag(total_revenue) over(order by month),2) as previous_month_rev,
    round(100*(total_revenue- lag(total_revenue) over(order by month))/ lag(total_revenue)
    over (order by month),2) as growth_percentage
  from monthly_rev
  order by month;
  
  -- 30. What was each customer's highest-value order?

	with cte as (
    select o.order_id, o.customer_id, sum(oi.quantity*oi.unit_price) as order_value
    from orders as o
    join order_items as oi
    on o.order_id=oi.order_id
    where o.order_status <> 'Cancelled'
    group by o.order_id, o.customer_id
    )
  
  select customer_id, order_id, order_value
  from (
  select*, row_number() over (partition by customer_id order by order_value desc) as rnk
  from cte) as t
  where rnk=1
  order by order_value desc
  limit 10;
  
  -- 31. What is each customer's lifetime value — CLV?
  
  select o.customer_id, sum(oi.quantity*oi.unit_price) as customer_lifetime_value
  from orders as o 
  join order_items as oi
  on o.order_id=oi.order_id
  where o.order_status <> 'Cancelled'
  group by o.customer_id
  order by customer_lifetime_value desc
  limit 10;
  
  -- 32. What percentage of customers make repeat purchases?
  
  with customer_order as (
		select customer_id, count(*) as total_orders
        from orders
        where order_status <> 'Cancelled'
        group by customer_id
        )
  select round(100 * count(case when total_orders>1 then 1 end)/ count(*),2)
  as repeat_purchase_rate
  from customer_order;
  
  
    
 