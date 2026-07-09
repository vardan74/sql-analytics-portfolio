CREATE TABLE IF NOT EXISTS sales_analysis AS
SELECT
    s.transaction_id,

    o.order_date,
    DATE(o.order_date) AS order_date_date,
    o.year,
    o.quarter,
    o.month,

    c.customer_name,
    c.city,
    c.zip_code,

    p.product_name,
    p.category,
    p.price,

    e.first_name  AS employee_first_name,
    e.last_name   AS employee_last_name,
    e.salary      AS employee_salary,

    s.quantity,
    s.discount,
    s.total_sales

FROM sales AS s
JOIN orders AS o
    ON s.order_id = o.order_id
JOIN customers AS c
    ON s.customer_id = c.customer_id
JOIN products AS p
    ON s.product_id = p.product_id
LEFT JOIN employees AS e
    ON s.employee_id = e.employee_id;


-------------------Adding indexes---------------------
CREATE INDEX idx_sales_analysis_order_date
    ON sales_analysis(order_date_date);

CREATE INDEX idx_sales_analysis_year
    ON sales_analysis(year);

CREATE INDEX idx_sales_analysis_city
    ON sales_analysis(city);

CREATE INDEX idx_sales_analysis_category
    ON sales_analysis(category);

select *
  from sales_analysis;

------------Task 1 | Complex Transaction Segmentation (CASE + WHERE)---------------

select city,category,total_sales,discount,
 case when (total_sales >10 and total_sales <100) then 'low value'
      when (total_sales >=100 and total_sales <300) then 'medium value'
	  else  'high-value' end as transaction_value,

 case when discount=0 then 'no-discount'
      when discount>0 and discount<0.15 then 'low-discount'
	  when discount>=0.15 and discount<0.35 then 'moderate-discount'
	  else 'heavily' end as discount_level 
	  
from sales_analysis
where year=2023 and category='Electronics'

----------Task 2 | Category-Level Performance Analysis (CASE + GROUP BY + HAVING)----------------

    select category, 		
		case when total_sales >400 then 'Strong Performer'
	         when total_sales>=200 then 'Average Performer'
	         else 'Under Performer' end as performance_label,
		SUM(total_sales) as Sales_total,
		count(transaction_id) as Number_of_transactions,
		AVG(discount) as Average_discount
	from sales_analysis
	where year=2023
	group by category,performance_label
	having SUM(total_sales)>13000
	order by SUM(total_sales);
	

	------------Task 3 | City-Level Activity Analysis (COUNT + HAVING + CASE)---------------

SELECT
    city,
    COUNT(*) AS transaction_volume,
    CASE
        WHEN COUNT(*) >= 4 THEN 'High Activity'
        WHEN COUNT(*) >= 2 THEN 'Medium Activity'
        ELSE 'Low Activity'
    END AS activity_tier
FROM sales_analysis
WHERE year = 2023
GROUP BY city
HAVING COUNT(*) >= 4
ORDER BY transaction_volume DESC;

-------------------------Task 4 | Discount Behavior Analysis (CASE + HAVING)---------------------

select category,
		avg(discount) as avg_discount,
		sum(total_sales) as total_sales,
		case when avg(discount) >0.15 then 'Discount-Heavy'
		     when avg(discount) >0.10 then 'Moderate Discount'
			 else 'Low or No Discount' end as discount_behavior
from sales_analysis
group by category
having avg(discount) >0.15
order by total_sales desc;

