-- Name            : Karan Raj Gupta
-- Roll Number     : RU-25-10653
-- Unit Number     : 4
-- Question Number : 4.2
-- Practical Title : Normalization Case Study: 1NF to BCNF

DROP SCHEMA IF EXISTS q4_2 CASCADE;
CREATE SCHEMA q4_2;
SET search_path TO q4_2;

-- Single table in 1NF: atomic values, key (order_id, product_id)
CREATE TABLE order_flat (
    order_id      INT,
    order_date    DATE NOT NULL,
    customer_id   INT NOT NULL,
    customer_name VARCHAR(60) NOT NULL,
    customer_city VARCHAR(40) NOT NULL,
    product_id    INT,
    product_name  VARCHAR(60) NOT NULL,
    unit_price    NUMERIC(10,2) NOT NULL,
    quantity      INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO order_flat VALUES
 (1,'2026-11-01',10,'Riya','Bhopal',100,'Pen',10,5),
 (1,'2026-11-01',10,'Riya','Bhopal',101,'Bag',800,1),
 (2,'2026-11-03',11,'Arjun','Indore',100,'Pen',10,2),
 (3,'2026-11-05',10,'Riya','Bhopal',102,'Lamp',450,1);

\echo '--- Original 1NF table ---'
SELECT * FROM order_flat ORDER BY order_id, product_id;

-- BCNF decomposition
CREATE TABLE customer (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(60) NOT NULL,
    customer_city VARCHAR(40) NOT NULL
);
CREATE TABLE product (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(60) NOT NULL,
    unit_price   NUMERIC(10,2) NOT NULL
);
CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    order_date  DATE NOT NULL,
    customer_id INT NOT NULL REFERENCES customer
);
CREATE TABLE order_item (
    order_id   INT REFERENCES orders,
    product_id INT REFERENCES product,
    quantity   INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (order_id, product_id)
);

INSERT INTO customer   SELECT DISTINCT customer_id, customer_name, customer_city FROM order_flat;
INSERT INTO product    SELECT DISTINCT product_id, product_name, unit_price FROM order_flat;
INSERT INTO orders     SELECT DISTINCT order_id, order_date, customer_id FROM order_flat;
INSERT INTO order_item SELECT order_id, product_id, quantity FROM order_flat;

CREATE VIEW rejoined AS
SELECT o.order_id, o.order_date, c.customer_id, c.customer_name, c.customer_city,
       p.product_id, p.product_name, p.unit_price, i.quantity
FROM order_item i
JOIN orders o USING (order_id)
JOIN customer c USING (customer_id)
JOIN product p USING (product_id);

\echo '--- Lossless join check: both counts must be 0 ---'
SELECT
 (SELECT COUNT(*) FROM (SELECT * FROM order_flat EXCEPT SELECT * FROM rejoined) a) AS missing_rows,
 (SELECT COUNT(*) FROM (SELECT * FROM rejoined EXCEPT SELECT * FROM order_flat) b) AS spurious_rows;

\echo '--- Insertion anomaly removed: a product can exist without an order ---'
INSERT INTO product VALUES (103,'Bottle',250);
SELECT * FROM product ORDER BY product_id;

\echo '--- Update anomaly removed: the city is changed in one row only ---'
UPDATE customer SET customer_city = 'Jabalpur' WHERE customer_id = 10;
SELECT DISTINCT customer_id, customer_city FROM rejoined ORDER BY customer_id;

\echo '--- Deletion anomaly removed: cancelling order 2 keeps the customer ---'
DELETE FROM order_item WHERE order_id = 2;
DELETE FROM orders WHERE order_id = 2;
SELECT * FROM customer ORDER BY customer_id;
