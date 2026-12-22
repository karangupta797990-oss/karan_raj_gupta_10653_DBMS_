-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 3
-- Question Number : 3.2
-- Practical Title : Retail Analytics Using Joins, Subqueries and Aggregates

DROP SCHEMA IF EXISTS q3_2 CASCADE;
CREATE SCHEMA q3_2;
SET search_path TO q3_2;

CREATE TABLE customer (
    customer_id INT PRIMARY KEY,
    name        VARCHAR(60) NOT NULL,
    city        VARCHAR(40) NOT NULL
);
CREATE TABLE product (
    product_id INT PRIMARY KEY,
    name       VARCHAR(60) NOT NULL,
    category   VARCHAR(30) NOT NULL,
    price      NUMERIC(10,2) NOT NULL CHECK (price > 0)
);
CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES customer,
    order_date  DATE NOT NULL
);
CREATE TABLE order_item (
    order_id   INT REFERENCES orders ON DELETE CASCADE,
    product_id INT REFERENCES product,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer VALUES
 (1,'Riya','Bhopal'), (2,'Arjun','Indore'), (3,'Sara','Pune'), (4,'Neil','Delhi'), (5,'Tara','Mumbai');
INSERT INTO product VALUES
 (1,'Laptop','Electronics',55000), (2,'Headphones','Electronics',2000),
 (3,'Office Chair','Furniture',7000), (4,'Desk','Furniture',9000),
 (5,'Notebook','Stationery',60), (6,'Printer','Electronics',12000);
INSERT INTO orders VALUES
 (101,1,'2026-09-05'), (102,2,'2026-09-18'), (103,1,'2026-10-02'),
 (104,3,'2026-10-21'), (105,4,'2026-11-11'), (106,2,'2026-11-25');
INSERT INTO order_item VALUES
 (101,1,1,55000), (101,2,2,2000), (102,3,1,7000), (102,5,10,60),
 (103,4,1,9000), (104,2,1,2000), (104,5,20,60), (105,1,2,55000),
 (106,3,2,7000);

\echo '--- 1. Customer-wise order totals (LEFT JOIN, includes customers with no orders) ---'
SELECT c.customer_id, c.name, COUNT(DISTINCT o.order_id) AS orders,
       COALESCE(SUM(i.quantity * i.unit_price), 0) AS total
FROM customer c
LEFT JOIN orders o USING (customer_id)
LEFT JOIN order_item i USING (order_id)
GROUP BY c.customer_id, c.name
ORDER BY total DESC;

\echo '--- 2. Products never ordered (correlated subquery) ---'
SELECT p.product_id, p.name FROM product p
WHERE NOT EXISTS (SELECT 1 FROM order_item i WHERE i.product_id = p.product_id);

\echo '--- 3. Highest-value order ---'
SELECT order_id, SUM(quantity * unit_price) AS order_value
FROM order_item GROUP BY order_id
ORDER BY order_value DESC FETCH FIRST 1 ROW WITH TIES;

\echo '--- 4. Monthly revenue ---'
SELECT to_char(o.order_date, 'YYYY-MM') AS month, SUM(i.quantity * i.unit_price) AS revenue
FROM orders o INNER JOIN order_item i USING (order_id)
GROUP BY month ORDER BY month;

\echo '--- 5. Category-wise sales above 10000 (HAVING) ---'
SELECT p.category, SUM(i.quantity) AS units, SUM(i.quantity * i.unit_price) AS sales
FROM product p INNER JOIN order_item i USING (product_id)
GROUP BY p.category
HAVING SUM(i.quantity * i.unit_price) > 10000
ORDER BY sales DESC;

\echo '--- 6. Customers spending above the average of ordering customers ---'
SELECT c.name, SUM(i.quantity * i.unit_price) AS total
FROM customer c JOIN orders o USING (customer_id) JOIN order_item i USING (order_id)
GROUP BY c.customer_id, c.name
HAVING SUM(i.quantity * i.unit_price) > (
    SELECT AVG(spend) FROM (
        SELECT SUM(i2.quantity * i2.unit_price) AS spend
        FROM orders o2 JOIN order_item i2 USING (order_id)
        GROUP BY o2.customer_id) t)
ORDER BY total DESC;
