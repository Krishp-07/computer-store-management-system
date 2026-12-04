USE computer_store_db;

-- ============================================================
-- 🔹 1–5 DDL
-- ============================================================

-- 1. CREATE — create a new table to log customer feedback
CREATE TABLE feedback (
    feedback_id   INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT,
    product_id    INT,
    rating        INT,
    comments      VARCHAR(255),
    feedback_date DATE,
    FOREIGN KEY (customer_id) REFERENCES customer(customer_id),
    FOREIGN KEY (product_id)  REFERENCES product(product_id)
);

-- 2. ALTER — add a new column 'loyalty_points' to the customer table
ALTER TABLE customer
ADD loyalty_points INT DEFAULT 0;

-- 3. ALTER MODIFY — change the data type of 'comments' to TEXT in feedback
ALTER TABLE feedback
MODIFY comments TEXT;

-- 4. TRUNCATE — remove all rows from feedback (keeps structure)
TRUNCATE TABLE feedback;

-- 5. DROP — drop the feedback table entirely
DROP TABLE IF EXISTS feedback;


-- ============================================================
-- 🔹 6–10 DML
-- ============================================================

-- 6. INSERT — add a single new product
INSERT INTO product (product_name, brand, category, price)
VALUES ('Gaming Keyboard', 'Logitech', 'Peripherals', 3500);

-- 7. INSERT — add multiple customers at once
INSERT INTO customer (name, phone, email, address) VALUES
('Arjun Mehta',  '9900011111', 'arjun101@gmail.com', 'Pune'),
('Sneha Rao',    '9900022222', 'sneha102@gmail.com', 'Bangalore'),
('Karan Tiwari', '9900033333', 'karan103@gmail.com', 'Delhi');

-- 8. UPDATE — increase the price of all Dell products by 500
UPDATE product
SET price = price + 500
WHERE brand = 'Dell';

-- 9. UPDATE — set loyalty_points to 100 for customers in Mumbai
UPDATE customer
SET loyalty_points = 100
WHERE address = 'Mumbai';

-- 10. DELETE — remove customers who have no loyalty points and are from Gaya
DELETE FROM customer
WHERE loyalty_points = 0
  AND address = 'Gaya';


-- ============================================================
-- 🔹 11–20 SIMPLE SELECT
-- ============================================================

-- 11. WHERE — find all products priced above 50000
SELECT *
FROM product
WHERE price > 50000;

-- 12. WHERE + AND — find Laptop products from Apple priced under 100000
SELECT *
FROM product
WHERE category = 'Laptop'
  AND brand = 'Apple'
  AND price < 100000;

-- 13. ORDER BY ASC — list all products sorted by price lowest to highest
SELECT product_name, brand, price
FROM product
ORDER BY price ASC;

-- 14. ORDER BY DESC — list all customers sorted by name Z to A
SELECT name, phone, email, address
FROM customer
ORDER BY name DESC;

-- 15. LIKE % — find customers whose name starts with 'A'
SELECT *
FROM customer
WHERE name LIKE 'A%';

-- 16. LIKE _ — find products whose brand is exactly 5 characters (e.g. 'Apple')
SELECT *
FROM product
WHERE brand LIKE '_____';

-- 17. DISTINCT — get unique cities where customers are located
SELECT DISTINCT address AS city
FROM customer
ORDER BY city;

-- 18. TOP (LIMIT in MySQL) — get the top 5 most expensive products
SELECT product_name, brand, price
FROM product
ORDER BY price DESC
LIMIT 5;

-- 19. SELECT columns — show only name, email, and address from customer
SELECT name, email, address
FROM customer;

-- 20. Alias — show product details with friendly column aliases
SELECT
    product_name  AS "Product Name",
    brand         AS "Brand",
    category      AS "Category",
    price         AS "Price (INR)"
FROM product;


-- ============================================================
-- 🔹 21–30 OPERATORS
-- ============================================================

-- 21. = — find the product with product_id equal to 5
SELECT *
FROM product
WHERE product_id = 5;

-- 22. <> — find all customers NOT from Delhi
SELECT name, address
FROM customer
WHERE address <> 'Delhi';

-- 23. > — find all products with price greater than 30000
SELECT product_name, price
FROM product
WHERE price > 30000;

-- 24. < — find all products with price less than 10000
SELECT product_name, brand, price
FROM product
WHERE price < 10000;

-- 25. >= — find products costing 50000 or more
SELECT product_name, brand, price
FROM product
WHERE price >= 50000;

-- 26. <= — find products costing 20000 or less
SELECT product_name, brand, price
FROM product
WHERE price <= 20000;

-- 27. BETWEEN — find products priced between 15000 and 40000
SELECT product_name, brand, price
FROM product
WHERE price BETWEEN 15000 AND 40000;

-- 28. AND — find online sales made in January 2026 with quantity > 3
SELECT *
FROM online_sales
WHERE sale_date BETWEEN '2026-01-01' AND '2026-01-31'
  AND quantity > 3;

-- 29. OR — find customers from Mumbai or Pune
SELECT name, address
FROM customer
WHERE address = 'Mumbai'
   OR address = 'Pune';

-- 30. IN — find products belonging to specific categories
SELECT product_name, category, price
FROM product
WHERE category IN ('Laptop', 'Desktop', 'Monitor');


-- ============================================================
-- 🔹 31–35 MORE OPERATORS + SET
-- ============================================================

-- 31. NOT IN — find products NOT in the Peripherals or Accessories category
SELECT product_name, category, price
FROM product
WHERE category NOT IN ('Peripherals', 'Accessories');

-- 32. Arithmetic + — show product price with 18% GST added
SELECT
    product_name,
    price                        AS base_price,
    price + (price * 0.18)       AS price_with_gst
FROM product;

-- 33. Arithmetic * — calculate total revenue per offline sale (qty × price)
SELECT
    os.offline_sale_id,
    os.quantity,
    p.price,
    os.quantity * p.price        AS total_value
FROM offline_sales os
JOIN product p ON os.product_id = p.product_id
LIMIT 20;

-- 34. UNION — combine list of all cities from both customer and supplier tables
SELECT address AS city, 'Customer' AS source FROM customer
UNION
SELECT company_name AS city, 'Supplier' AS source FROM supplier
ORDER BY source, city;

-- 35. INTERSECT — find product_ids that appear in both online_sales and offline_sales
SELECT product_id FROM online_sales
INTERSECT
SELECT product_id FROM offline_sales;


-- ============================================================
-- 🔹 36–40 ADVANCED
-- ============================================================

-- 36. Aggregate — total revenue, average order value, min and max sale from retail_bill
SELECT
    COUNT(*)                   AS total_bills,
    SUM(total_amount)          AS total_revenue,
    ROUND(AVG(total_amount),2) AS avg_bill_amount,
    MIN(total_amount)          AS min_bill,
    MAX(total_amount)          AS max_bill
FROM retail_bill;

-- 37. GROUP BY — total quantity sold per product in online_sales
SELECT
    p.product_name,
    SUM(os.quantity)           AS total_qty_sold,
    COUNT(os.online_sale_id)   AS number_of_orders
FROM online_sales os
JOIN product p ON os.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_qty_sold DESC;

-- 38. Nested Subquery — find products whose price is above the average product price
SELECT product_name, brand, price
FROM product
WHERE price > (
    SELECT AVG(price)
    FROM product
)
ORDER BY price DESC;
USE computer_store_db;

-- 39. JOIN — show customer name and the product they bought
SELECT
    c.name AS customer_name,
    p.product_name,
    s.quantity,
    s.sale_date
FROM sales s
JOIN customer c ON s.customer_id = c.customer_id
JOIN product p  ON s.product_id  = p.product_id;

-- 40. VIEW — create a simple view to see product name and its stock quantity
CREATE OR REPLACE VIEW vw_product_stock AS
SELECT
    p.product_name,
    s.available_quantity
FROM product p
JOIN stock s ON p.product_id = s.product_id;

-- Query the view
SELECT * FROM vw_product_stock;
