-- File: sales_analysis_query.sql
-- Purpose: To analyze retail sales by joining multiple tables
-- Author: Debasish Sahoo
-- Date: 2025-11-10

SELECT 
    c.customer_id,
    c.customer_name,
    c.email,
    o.order_id,
    o.order_date,
    o.total_amount,
    p.product_id,
    p.product_name,
    p.category,
    p.unit_price,
    s.store_id,
    s.store_name,
    s.city,
    e.employee_id,
    e.first_name AS employee_first_name,
    e.last_name AS employee_last_name,
    e.department,
    sh.shipment_id,
    sh.shipment_date,
    sh.delivery_status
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
