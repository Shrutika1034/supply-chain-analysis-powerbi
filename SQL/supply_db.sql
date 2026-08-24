use supply_db;
select * from orders;
select * from data_dictionary;
select * from ordered_items;
select * from customer_information;
select * from departments;
select * from product_categories;
select * from products_info;

select count(*) from orders; -- 2152
select count(*) from data_dictionary; -- 999
select count(*) from ordered_items; -- 4783
select  count(*) from customer_information; -- 4461
select count(*) from departments; -- 12
select count(*) from product_categories; -- 51
select count(*) from products_info; -- 72


SELECT COUNT( distinct order_id) as total_orders FROM orders; -- 2152
(SELECT COUNT(distinct product_id) as total_products FROM products_info); -- 72
(SELECT COUNT(id) as total_customers FROM customer_information); -- 4461

/*
Get the number of orders by the Type of Transaction. 
Please exclude orders shipped from Sangli and Srinagar. 
Also, exclude the SUSPECTED_FRAUD cases based on the Order Status. 
Sort the result in the descending order based on the number of orders.
*/
select type as type_of_transaction,
count(Order_id) as NoOfOrders
from orders
where order_city
not in("Sangli","Srinagar")
and order_status <> "SUSPECTED_FRAUD"
group by type_of_transaction
order by NoOfOrders desc;

/*
Get the list of the Top 3 customers based on the completed orders along with the following details:
Customer Id
Customer First Name
Customer City
Customer State
Number of completed orders
Total Sales
*/
select * from customer_information;
select * from orders;
select * from ordered_items;

create view customer_orders as
select o.order_id,o.order_status,
oi.sales,
c.id as Customer_id,concat(c.First_name," ",c.last_name) as customerName,c.city,c.state
from orders as o join ordered_items as oi 
on o.order_id = oi.order_id
join customer_information as c
on c.id = o.customer_id;

select * from customer_orders ;
 
select Customer_id,customerName ,city,state,
count(distinct order_id) as orders,
round(sum(sales),2) as total_sales
from customer_orders
where order_status = "Complete"
group by Customer_id,customerName,city, state
order by orders desc, total_sales desc
limit 3;

/*
Create a new field as shipment compliance based on Real_Shipping_Days and Scheduled_Shipping_Days. It should have the following values:
Cancelled shipment - If the Order Status is SUSPECTED_FRAUD or CANCELED
Within schedule - If shipped within the scheduled number of days 
On time - If shipped exactly as per schedule
Upto 2 days of delay - If shipped beyond schedule but delay upto 2 days
Beyond 2 days of delay - If shipped beyond schedule with delay beyond 2 days
Which shipping mode was observed to have the greatest number of delayed orders?
*/
select * from orders;

create view shipment_status as
select order_id,real_shipping_days,shipping_mode,scheduled_shipping_days,order_status,
case when order_status in("SUSPECTED_FRAUD","CANCELED") then "Cancelled_shipment"
	 when real_shipping_days < scheduled_shipping_days then "within_schedule"
     when real_shipping_days = scheduled_shipping_days then"On_Time"
     when real_shipping_days - scheduled_shipping_days <= 2 then "Upto 2 days of delay"
     when real_shipping_days - scheduled_shipping_days > 2  then "Beyond 2 days of delay"
     else null end as Shipment_compliance
     from orders;
     
select * from shipment_status;
select Shipping_mode,count(order_id) as delayed_orders from shipment_status
as Ship_comp where Shipment_compliance like "%delay%"
     group by shipping_mode
     order by delayed_orders desc;
     
/*
Get the order count by the Shipping Mode and the Department Name. 
Consider departments with at least 40 closed/completed orders.
*/
select d.Name as Department_Name, o.Shipping_Mode,count(distinct o.order_id) as order_count
from orders o join ordered_items oi
on o.order_id = oi.order_id
join products_info p
on oi.item_id = p.product_id
join departments d
on p.Department_Id = d.Id
where o.order_status in  ("CLOSED", "COMPLETE")
group by o.Shipping_Mode,d.Name
having count(distinct o.order_id) >= 40
order by d.Name,o.Shipping_Mode; -- its wrong as per question

with ord_dep as
(
select d.Name as Department_Name, o.Shipping_Mode, o.order_id,o.order_status
from orders o join ordered_items oi
on o.order_id = oi.order_id
join products_info p
on oi.item_id = p.product_id
join departments d
on p.Department_Id = d.Id
), dep40 as
(
select count(distinct order_id) as orders_count,Department_Name
from ord_dep
where order_status in  ("CLOSED", "COMPLETE")
group by Department_Name
having orders_count >= 40
) select shipping_mode, Department_Name,count(distinct order_id)as orders_count
from ord_dep
where Department_Name in (select Department_Name from dep40)
group by shipping_mode,Department_Name;



/*
An order is cancelled when the status of the order is either cancelled or SUSPECTED_FRAUD. 
Obtain the list of states by the order cancellation % and sort them in the descending order of the cancellation % 
Definition: Cancellation % = Cancelled order / Total Orders
*/
with can_orders as    
(
select Order_State,
COUNT(Order_Id) AS Cancelled_Orders from orders 
where order_status in ("CANCELED", "SUSPECTED_FRAUD")
group by Order_State
),total_orders as 
(
SELECT Order_State,
COUNT(Order_Id) AS Total_Orders
FROM orders
GROUP BY Order_State
) select t.order_state,c.Cancelled_Orders,t.total_orders,
round((c.Cancelled_Orders/t.total_orders)*100,2) as can_percentage
from total_orders t left join can_orders c
on t.order_state = c.order_state
order by can_percentage desc;

with c1 as
(
select *,case when order_status in ("CANCELED", "SUSPECTED_FRAUD") then 1
              else 0 end as is_cancelled
              from orders
)select order_state,count(order_id) as total_orders,
round(sum(is_cancelled)/count(order_id)*100,2) as can_percentage
from c1
group by order_state
order by can_percentage desc;

USE supply_db;

SELECT DATABASE();

SHOW TABLES;

DESCRIBE orders;
DESCRIBE ordered_items;
DESCRIBE customer_information;
DESCRIBE departments;
DESCRIBE product_categories;

CREATE TABLE Dim_Date (
    date_key      INT PRIMARY KEY,
    full_date     DATE,
    day           INT,
    month         INT,
    month_name    VARCHAR(20),
    quarter       VARCHAR(2),
    year          INT,
    day_of_week   VARCHAR(10)
);

CREATE TABLE Dim_Customer (
    customer_key  INT PRIMARY KEY AUTO_INCREMENT,
    customer_id   INT,
    first_name    VARCHAR(100),
    last_name     VARCHAR(100),
    city          VARCHAR(100),
    state         VARCHAR(100),
    segment       VARCHAR(50),
    zipcode       INT
);

CREATE TABLE Dim_Product (
    product_key      INT PRIMARY KEY AUTO_INCREMENT,
    product_id        INT,
    product_name      VARCHAR(255),
    category_name     VARCHAR(100),
    department_name   VARCHAR(100),
    product_price     DECIMAL(10,2)
);

CREATE TABLE Dim_Geography (
    geography_key  INT PRIMARY KEY AUTO_INCREMENT,
    order_city     VARCHAR(100),
    order_state    VARCHAR(100),
    order_region   VARCHAR(50)
);

CREATE TABLE Dim_Shipping (
    shipping_key   INT PRIMARY KEY AUTO_INCREMENT,
    order_type     VARCHAR(20),
    order_status   VARCHAR(30),
    shipping_mode  VARCHAR(30)
);

CREATE TABLE Fact_Order_Sales (
    date_key                 INT REFERENCES Dim_Date(date_key),
    customer_key             INT REFERENCES Dim_Customer(customer_key),
    product_key              INT REFERENCES Dim_Product(product_key),
    geography_key            INT REFERENCES Dim_Geography(geography_key),
    shipping_key              INT REFERENCES Dim_Shipping(shipping_key),
    order_id                  INT,                  -- degenerate dimension: kept for order-level counts
    order_item_id              INT PRIMARY KEY,
    quantity_sold              INT,
    sales_amount                DECIMAL(10,2),
    real_shipping_days           INT,
    scheduled_shipping_days       INT,
    shipping_delay_days            INT
);

USE supply_db;

TRUNCATE TABLE Dim_Date;

-- Dim_Date: one row per distinct order date, decomposed into calendar attributes
INSERT INTO Dim_Date (
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year,
    day_of_week
)
SELECT DISTINCT
    CAST(DATE_FORMAT(STR_TO_DATE(Order_Date, '%d-%m-%Y'), '%Y%m%d') AS UNSIGNED),
    STR_TO_DATE(Order_Date, '%d-%m-%Y'),
    DAY(STR_TO_DATE(Order_Date, '%d-%m-%Y')),
    MONTH(STR_TO_DATE(Order_Date, '%d-%m-%Y')),
    MONTHNAME(STR_TO_DATE(Order_Date, '%d-%m-%Y')),
    CONCAT('Q', QUARTER(STR_TO_DATE(Order_Date, '%d-%m-%Y'))),
    YEAR(STR_TO_DATE(Order_Date, '%d-%m-%Y')),
    DAYNAME(STR_TO_DATE(Order_Date, '%d-%m-%Y'))
FROM orders
WHERE Order_Date IS NOT NULL;

SELECT *
FROM Dim_Date
ORDER BY full_date
LIMIT 10;

SELECT COUNT(*) AS total_dates
FROM Dim_Date;

INSERT INTO Dim_Date (
    date_key,
    full_date,
    day,
    month,
    month_name,
    quarter,
    year,
    day_of_week
)
SELECT DISTINCT
    CAST(
        DATE_FORMAT(
            STR_TO_DATE(Order_Date, '%d-%m-%Y'),
            '%Y%m%d'
        ) AS UNSIGNED
    ) AS date_key,

    STR_TO_DATE(Order_Date, '%d-%m-%Y') AS full_date,

    DAY(
        STR_TO_DATE(Order_Date, '%d-%m-%Y')
    ) AS day,

    MONTH(
        STR_TO_DATE(Order_Date, '%d-%m-%Y')
    ) AS month,

    MONTHNAME(
        STR_TO_DATE(Order_Date, '%d-%m-%Y')
    ) AS month_name,

    CONCAT(
        'Q',
        QUARTER(
            STR_TO_DATE(Order_Date, '%d-%m-%Y')
        )
    ) AS quarter,

    YEAR(
        STR_TO_DATE(Order_Date, '%d-%m-%Y')
    ) AS year,

    DAYNAME(
        STR_TO_DATE(Order_Date, '%d-%m-%Y')
    ) AS day_of_week

FROM orders
WHERE Order_Date IS NOT NULL;

-- Dim_Customer: one row per customer, carried over as-is
INSERT INTO Dim_Customer (
    customer_id,
    first_name,
    last_name,
    city,
    state,
    segment,
    zipcode
)
SELECT
    Id,
    First_Name,
    Last_Name,
    City,
    State,
    Segment,
    Zipcode
FROM customer_information;

SELECT COUNT(*) AS total_customers
FROM Dim_Customer;

SELECT *
FROM Dim_Customer
LIMIT 10;

-- Dim_Product: category and department flattened onto the product row
INSERT INTO Dim_Product (
    product_id,
    product_name,
    category_name,
    department_name,
    product_price
)
SELECT
    p.Product_Id,
    p.Product_Name,
    c.Name AS category_name,
    d.Name AS department_name,
    p.Product_Price
FROM products_info p
JOIN product_categories c
    ON p.Category_Id = c.Id
JOIN departments d
    ON p.Department_Id = d.Id;

SELECT COUNT(*) AS total_products
FROM Dim_Product;

SELECT *
FROM Dim_Product
LIMIT 10;

-- Dim_Geography: distinct shipping destinations seen in orders
INSERT INTO Dim_Geography (
    order_city,
    order_state,
    order_region
)
SELECT DISTINCT
    Order_City,
    Order_State,
    Order_Region
FROM orders;

SELECT COUNT(*) AS total_geographies
FROM Dim_Geography;

SELECT *
FROM Dim_Geography
LIMIT 10;

-- Dim_Shipping: distinct combinations of order type, status, and shipping mode
INSERT INTO Dim_Shipping (
    order_type,
    order_status,
    shipping_mode
)
SELECT DISTINCT
    Type,
    Order_Status,
    Shipping_Mode
FROM orders;

SELECT COUNT(*) AS total_shipping_combinations
FROM Dim_Shipping;

SELECT *
FROM Dim_Shipping
ORDER BY shipping_key
LIMIT 10;

-- Fact_Order_Sales: one row per order line item, resolved to every dimension's surrogate key
INSERT INTO Fact_Order_Sales (
    date_key,
    customer_key,
    product_key,
    geography_key,
    shipping_key,
    order_id,
    order_item_id,
    quantity_sold,
    sales_amount,
    real_shipping_days,
    scheduled_shipping_days,
    shipping_delay_days
)
SELECT
    CAST(
        DATE_FORMAT(
            STR_TO_DATE(o.Order_Date, '%d-%m-%Y'),
            '%Y%m%d'
        ) AS UNSIGNED
    ) AS date_key,

    dc.customer_key,

    dp.product_key,

    dg.geography_key,

    ds.shipping_key,

    o.Order_Id,

    oi.Order_Item_Id,

    oi.Quantity,

    oi.Sales,

    o.Real_Shipping_Days,

    o.Scheduled_Shipping_Days,

    o.Real_Shipping_Days - o.Scheduled_Shipping_Days
        AS shipping_delay_days

FROM ordered_items oi

JOIN orders o
    ON oi.Order_Id = o.Order_Id

JOIN Dim_Customer dc
    ON o.Customer_Id = dc.customer_id

JOIN Dim_Product dp
    ON oi.Item_Id = dp.product_id

JOIN Dim_Geography dg
    ON o.Order_City = dg.order_city
    AND o.Order_State = dg.order_state
    AND o.Order_Region = dg.order_region

JOIN Dim_Shipping ds
    ON o.Type = ds.order_type
    AND o.Order_Status = ds.order_status
    AND o.Shipping_Mode = ds.shipping_mode;


SELECT COUNT(*) AS fact_rows
FROM Fact_Order_Sales;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT order_item_id) AS total_order_items,
    SUM(quantity_sold) AS total_quantity,
    SUM(sales_amount) AS total_sales
FROM Fact_Order_Sales;

SELECT *
FROM Fact_Order_Sales
LIMIT 10;

-- Query 1 — Revenue by department, by quarter
SELECT
    dd.year,
    dd.quarter,
    dp.department_name,
    SUM(f.sales_amount) AS revenue
FROM Fact_Order_Sales f
JOIN Dim_Date dd
    ON f.date_key = dd.date_key
JOIN Dim_Product dp
    ON f.product_key = dp.product_key
GROUP BY
    dd.year,
    dd.quarter,
    dp.department_name
ORDER BY
    dd.year,
    dd.quarter,
    revenue DESC;
    
-- Query 2 — Top 5 products by revenue
SELECT
    dp.product_name,
    SUM(f.sales_amount) AS revenue,
    SUM(f.quantity_sold) AS units_sold
FROM Fact_Order_Sales f
JOIN Dim_Product dp
    ON f.product_key = dp.product_key
GROUP BY dp.product_name
ORDER BY revenue DESC
LIMIT 5;

-- Query 3 — Average Shipping Delay by Shipping Mode
SELECT
    ds.shipping_mode,
    ROUND(AVG(f.shipping_delay_days), 2) AS avg_delay_days,
    COUNT(*) AS order_lines
FROM Fact_Order_Sales f
JOIN Dim_Shipping ds
    ON f.shipping_key = ds.shipping_key
GROUP BY ds.shipping_mode
ORDER BY avg_delay_days DESC; 

-- Query 4 — Percentage of Late Deliveries
SELECT
    ds.shipping_mode,
    ROUND(
        100.0 *
        SUM(
            CASE
                WHEN f.shipping_delay_days > 0 THEN 1
                ELSE 0
            END
        ) / COUNT(*),
        1
    ) AS pct_late
FROM Fact_Order_Sales f
JOIN Dim_Shipping ds
    ON f.shipping_key = ds.shipping_key
GROUP BY ds.shipping_mode
ORDER BY pct_late DESC;

-- Query 5 — Revenue by Customer Segment
SELECT
    dc.segment,
    SUM(f.sales_amount) AS revenue,
    COUNT(DISTINCT f.order_id) AS orders
FROM Fact_Order_Sales f
JOIN Dim_Customer dc
    ON f.customer_key = dc.customer_key
GROUP BY dc.segment
ORDER BY revenue DESC;

-- Query 6 — Top 5 States by Revenue
SELECT
    dg.order_state,
    SUM(f.sales_amount) AS revenue
FROM Fact_Order_Sales f
JOIN Dim_Geography dg
    ON f.geography_key = dg.geography_key
GROUP BY dg.order_state
ORDER BY revenue DESC
LIMIT 5;

-- -- 
SELECT 'Dim_Date' AS table_name, COUNT(*) AS row_count
FROM Dim_Date

UNION ALL

SELECT 'Dim_Customer', COUNT(*)
FROM Dim_Customer

UNION ALL

SELECT 'Dim_Product', COUNT(*)
FROM Dim_Product

UNION ALL

SELECT 'Dim_Geography', COUNT(*)
FROM Dim_Geography

UNION ALL

SELECT 'Dim_Shipping', COUNT(*)
FROM Dim_Shipping

UNION ALL

SELECT 'Fact_Order_Sales', COUNT(*)
FROM Fact_Order_Sales;




