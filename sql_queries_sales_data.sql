use sales_project;
CREATE TABLE sales_project.sales_data AS SELECT * FROM work.sample;
desc sales_data;
select * from sales_data;
desc sales_data;
update sales_data set ship_date_formatted=date_format((str_to_date(ship_date_formatted,'%d-%m-%Y' )),'%Y-%m-%d');
alter table sales_data modify ship_date_formatted date after order_date_formatted ;

#SQL ANALYSIS

# 1. Total Revenue
SELECT SUM(sales) AS total_revenue
FROM sales_data;

#2. TOTAL PROFIT
SELECT SUM(profit) AS total_profit
FROM sales_data;

#3. TOP 10 PRODUCTS ACCORDING TO SALES
select product_name as  Product,sum(sales) as Revenue 
from sales_data
 group by product_name 
 order by revenue desc limit 10;
 
 #4. REGION WISE SALES
 SELECT Region,
       SUM(sales) AS Revenue
FROM sales_data
GROUP BY region
ORDER BY revenue DESC;

#5. MONTHLY SALES TRENDS
SELECT monthname(order_date_formatted) AS Month,
       SUM(sales) AS Monthly_Sales
FROM sales_data
GROUP BY month;

#6. LOSS MAKING PRODUCTS
SELECT product_name,
       SUM(profit) AS total_profit
FROM sales_data
GROUP BY product_name
HAVING total_profit < 0
order by total_profit asc;

#7. CUSTOMER SEGMENTATION USING CASE FROM HIGH TO LOW
select customer_name,sum(sales) as Total_Spending,
case 
when sum(sales)>=10000 then 'High Value'
when sum(sales)<10000 and sum(sales)>5000 then 'Medium Value'
else 'Low Value'
end as Custome_Segment
from sales_data 
group by customer_name order by total_spending desc;

#8. REPEATING CUSTOMERS
SELECT
    customer_name,
    COUNT(distinct order_id) AS total_orders
FROM sales_data
GROUP BY customer_name
HAVING total_orders > 1
ORDER BY total_orders DESC;

#9. MONTH OVER MONTH GROWTH ANALYSIS
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date_formatted,'%Y-%m') AS month,
        SUM(sales) AS revenue
    FROM sales_data
    GROUP BY month
)
SELECT
    month,revenue,
    LAG(revenue) OVER(
        ORDER BY month
    ) AS previous_month ,
ROUND(((revenue - LAG(revenue)
            OVER(ORDER BY month))
            /
            LAG(revenue)
            OVER(ORDER BY month)
        ) * 100,
        2
    ) AS growth_percentage

FROM monthly_sales;

#10. MONTHLY REVENUE BY STORED PROCEDURE
DELIMITER //
CREATE PROCEDURE MonthlyRevenue()
BEGIN
    SELECT
        DATE_FORMAT(order_date_formatted,'%Y-%m') AS month,
        SUM(sales) AS revenue
    FROM sales_data
    GROUP BY month
    ORDER BY month;
END //
DELIMITER ;
call MonthlyRevenue();

#11. CREATING VIEW 
CREATE VIEW sales_summary AS
SELECT
    region,
    category,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
FROM sales_data
GROUP BY region, category;
select * from sales_summary;

#12. CONTRIBUTION OF REGION IN SALES IN PERCENTAGE
SELECT
    region,
    SUM(sales) AS regional_sales,
    ROUND(
        SUM(sales) * 100 /
        SUM(SUM(sales)) OVER(),
        2
    ) AS contribution_percentage
FROM sales_data
GROUP BY region;
#13. TOP 5 CUSTOMER BY REVENUE USING CTE
WITH customer_revenue AS (
    SELECT
        customer_name,
        SUM(sales) AS total_revenue
    FROM sales_data
    GROUP BY customer_name 
)
select customer_name,total_revenue,dense_rank() over(order by total_revenue desc) as Customer_Rank
 from customer_revenue limit 5;

#14. TOP 2 SELLING PRODUCT REGION WISE
WITH product_sales AS (
    SELECT
        region,
        product_name,sum(sales) as total_sales
    FROM sales_data
    GROUP BY region, product_name
),

ranked_products AS (
    SELECT *,
           RANK() OVER(
               PARTITION BY region
               ORDER BY total_sales DESC
           ) AS rnk
    FROM product_sales
)
SELECT
    region,
    product_name,
    total_sales
FROM ranked_products
WHERE rnk =1 or rnk=2;
#15. RUNNING TOTAL OF MONTHLY SALES
WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(order_date_formatted,'%Y-%m') AS month,
        SUM(sales) AS revenue
    FROM sales_data
    GROUP BY month
)

SELECT
    Month,
    Revenue,
    SUM(revenue) OVER(
        ORDER BY month
    ) AS Running_total
FROM monthly_sales;
