-- File: sales_analysis_query.sql
-- Purpose: To analyze retail sales and load transformed data into a summary table
-- Author: Debasish Sahoo
-- Date: 2025-11-10

INSERT INTO Sales_Analysis_Final (
    customer_id,
    customer_full_name,
    email_domain,
    order_id,
    order_date,
    total_amount_usd,
    product_name_upper,
    category,
    store_name_city,
    sales_rep_name,
    department,
    shipment_id,
    shipment_date,
    delivery_status
)
SELECT 
    c.customer_id,
    CONCAT(UPPER(c.customer_name), ' - ', c.customer_id) AS customer_full_name,
    SUBSTRING_INDEX(c.email, '@', -1) AS email_domain,
    o.order_id,
    DATE_FORMAT(o.order_date, '%Y-%m-%d') AS order_date,
    ROUND(o.total_amount * 1.12, 2) AS total_amount_usd,  -- assume conversion to USD
    UPPER(p.product_name) AS product_name_upper,
    p.category,
    CONCAT(s.store_name, ' (', s.city, ')') AS store_name_city,
    CONCAT(e.first_name, ' ', e.last_name) AS sales_rep_name,
    e.department,
    sh.shipment_id,
    DATE_FORMAT(sh.shipment_date, '%d-%m-%Y') AS shipment_date,
    CASE 
        WHEN sh.delivery_status = 'Delivered' THEN 'Completed'
        ELSE 'Pending'
    END AS delivery_status
FROM Customers AS c
INNER JOIN Orders AS o
    ON c.customer_id = o.customer_id
    AND c.region = o.region
INNER JOIN OrderDetails AS od
    ON o.order_id = od.order_id
    AND od.status = 'Delivered'
INNER JOIN Products AS p
    ON od.product_id = p.product_id
    AND p.is_active = 1
LEFT JOIN Stores AS s
    ON o.store_id = s.store_id
    AND s.is_open = 1
LEFT JOIN Employees AS e
    ON o.sales_rep_id = e.employee_id
    AND e.department = 'Sales'
LEFT JOIN Shipments AS sh
    ON o.order_id = sh.order_id
    AND sh.is_expedited = 0
WHERE 
    o.order_date BETWEEN '2025-01-01' AND '2025-12-31'
    AND o.total_amount > 100
    AND c.status = 'Active'
ORDER BY 
    o.order_date DESC, 
    c.customer_name ASC;
