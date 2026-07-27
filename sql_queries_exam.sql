-- ============================================================
-- E-Commerce Database — Sample Data & SQL Queries
-- Task B — SQL Exam Submission | Patrick Pucan
-- ============================================================


-- ─────────────────────────────────────────────
-- SCHEMA — CREATE TABLES
-- ─────────────────────────────────────────────

CREATE TABLE customers (
    id         INT          PRIMARY KEY,
    name       VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    country    VARCHAR(100) NOT NULL,
    created_at DATETIME     NOT NULL
);

CREATE TABLE products (
    id         INT            PRIMARY KEY,
    name       VARCHAR(150)   NOT NULL,
    sku        VARCHAR(50)    NOT NULL UNIQUE,
    price      DECIMAL(10,2)  NOT NULL,
    stock_qty  INT            NOT NULL DEFAULT 0
);

CREATE TABLE orders (
    id           INT           PRIMARY KEY,
    customer_id  INT           NOT NULL,
    status       VARCHAR(20)   NOT NULL,  -- completed | pending | refunded | cancelled
    total_amount DECIMAL(10,2) NOT NULL,
    created_at   DATETIME      NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

CREATE TABLE order_items (
    id         INT           PRIMARY KEY,
    order_id   INT           NOT NULL,
    product_id INT           NOT NULL,
    quantity   INT           NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(id),
    FOREIGN KEY (product_id) REFERENCES products(id)
);


-- ─────────────────────────────────────────────
-- SAMPLE DATA
-- ─────────────────────────────────────────────

-- Customers: mix of UK, US, AU, PH
-- Includes 2 customers with no completed orders (IDs 13 & 14) to test Q4
INSERT INTO customers (id, name, email, country, created_at) VALUES
(1,  'James Harrington',   'james.h@email.co.uk',    'United Kingdom', '2024-01-15 09:00:00'),
(2,  'Sophie Turner',      'sophie.t@email.co.uk',    'United Kingdom', '2024-03-22 10:30:00'),
(3,  'Liam Gallagher',     'liam.g@email.co.uk',      'United Kingdom', '2024-06-10 14:00:00'),
(4,  'Emma Watson',        'emma.w@email.co.uk',      'United Kingdom', '2024-08-05 08:45:00'),
(5,  'Oliver Bennett',     'oliver.b@email.co.uk',    'United Kingdom', '2024-11-20 11:15:00'),
(6,  'John Smith',         'john.s@email.com',        'United States',  '2024-02-18 13:00:00'),
(7,  'Sarah Johnson',      'sarah.j@email.com',       'United States',  '2024-04-30 16:00:00'),
(8,  'Michael Brown',      'michael.b@email.com',     'United States',  '2024-07-12 09:30:00'),
(9,  'Patrick Pucan',      'pjpucan@email.com',       'Philippines',    '2024-05-01 08:00:00'),
(10, 'Maria Santos',       'maria.s@email.ph',        'Philippines',    '2024-09-14 10:00:00'),
(11, 'Chris Thompson',     'chris.t@email.au',        'Australia',      '2024-03-05 07:00:00'),
(12, 'Jessica Williams',   'jessica.w@email.au',      'Australia',      '2024-10-18 12:00:00'),
(13, 'No Orders Customer', 'noorders@email.com',      'United States',  '2024-12-01 09:00:00'),
(14, 'UK No Orders',       'uk.noorders@email.co.uk', 'United Kingdom', '2025-01-10 08:00:00');

-- Products
INSERT INTO products (id, name, sku, price, stock_qty) VALUES
(1,  'Classic White Tee',       'TEE-WHT-001', 29.99,  500),
(2,  'Premium Black Hoodie',    'HOD-BLK-002', 79.99,  300),
(3,  'Slim Fit Chinos',         'CHN-KHK-003', 59.99,  200),
(4,  'Athletic Running Shorts', 'SHT-GRY-004', 34.99,  400),
(5,  'Denim Jacket',            'JKT-DNM-005', 99.99,  150),
(6,  'Polo Shirt',              'POL-NVY-006', 44.99,  350),
(7,  'Wool Beanie',             'BNE-GRN-007', 19.99,  600),
(8,  'Canvas Sneakers',         'SNK-WHT-008', 89.99,  250),
(9,  'Leather Belt',            'BLT-BRN-009', 24.99,  450),
(10, 'Cargo Shorts',            'CGO-OLV-010', 49.99,  320);

-- Orders — spread across the last 12 months so Q5 returns monthly data
-- Includes non-completed statuses (pending, refunded, cancelled) to test Q5 filtering
INSERT INTO orders (id, customer_id, status, total_amount, created_at) VALUES
(1,  1,  'completed', 149.97, '2025-08-31 10:00:00'),
(2,  1,  'completed', 219.96, '2025-09-30 10:00:00'),
(3,  2,  'completed',  89.99, '2025-10-30 10:00:00'),
(4,  2,  'completed', 199.95, '2025-11-29 10:00:00'),
(5,  3,  'completed', 329.94, '2025-12-29 10:00:00'),
(6,  4,  'completed',  59.99, '2026-01-28 10:00:00'),
(7,  4,  'completed', 449.93, '2026-02-27 10:00:00'),
(8,  6,  'completed', 179.97, '2026-03-29 10:00:00'),
(9,  7,  'completed', 259.96, '2026-04-28 10:00:00'),
(10, 8,  'completed', 399.95, '2026-05-28 10:00:00'),
(11, 9,  'completed', 129.98, '2026-06-12 10:00:00'),
(12, 10, 'completed', 249.97, '2026-06-27 10:00:00'),
(13, 11, 'completed', 189.96, '2026-07-07 10:00:00'),
(14, 12, 'completed', 359.94, '2026-07-12 10:00:00'),
(15, 5,  'completed', 499.93, '2026-07-17 10:00:00'),
(16, 1,  'completed', 299.97, '2026-07-19 10:00:00'),
(17, 3,  'completed', 189.98, '2026-07-21 10:00:00'),
(18, 6,  'completed', 159.98, '2026-07-22 10:00:00'),
(19, 7,  'completed', 229.97, '2026-07-23 10:00:00'),
(20, 9,  'completed', 349.96, '2026-07-24 10:00:00'),
(21, 11, 'completed', 279.97, '2026-07-25 10:00:00'),
(22, 2,  'completed', 149.98, '2026-07-26 10:00:00'),
(23, 8,  'completed', 199.97, '2025-08-31 10:00:00'),
(24, 4,  'completed', 389.95, '2026-07-02 10:00:00'),
(25, 12, 'completed', 289.96, '2026-07-20 10:00:00'),
(26, 1,  'pending',    79.99, '2026-07-26 09:00:00'),
(27, 3,  'refunded',   99.99, '2025-12-07 10:00:00'),
(28, 5,  'cancelled', 149.99, '2026-01-20 08:00:00'),
(29, 6,  'pending',    59.99, '2026-07-25 11:00:00'),
(30, 10, 'refunded',   89.99, '2026-06-27 14:00:00');

-- Order Items — quantities set high enough so Classic White Tee and Wool Beanie exceed 100 units (Q3)
INSERT INTO order_items (id, order_id, product_id, quantity, unit_price) VALUES
(1,  1,  1, 30, 29.99), (2,  1,  7, 20, 19.99),
(3,  2,  2, 15, 79.99), (4,  2,  4, 25, 34.99),
(5,  3,  2, 10, 79.99), (6,  3,  7, 15, 19.99),
(7,  4,  3, 20, 59.99), (8,  4,  9, 10, 24.99),
(9,  5,  1, 25, 29.99), (10, 5,  4, 20, 34.99),
(11, 6,  3, 10, 59.99),
(12, 7,  5, 15, 99.99), (13, 7,  9, 20, 24.99),
(14, 8,  1, 20, 29.99), (15, 8,  7, 15, 19.99),
(16, 9,  6, 20, 44.99), (17, 9,  9, 15, 24.99),
(18, 10, 5, 10, 99.99), (19, 10, 6, 20, 44.99),
(20, 11, 1, 15, 29.99), (21, 11, 10, 10, 49.99),
(22, 12, 2, 15, 79.99), (23, 12, 7, 20, 19.99),
(24, 13, 4, 15, 34.99), (25, 13, 6, 10, 44.99),
(26, 14, 5, 10, 99.99), (27, 14, 8, 15, 89.99),
(28, 15, 5, 12, 99.99), (29, 15, 8, 10, 89.99),
(30, 16, 1, 20, 29.99), (31, 16, 4, 15, 34.99),
(32, 17, 6, 15, 44.99), (33, 17, 7, 15, 19.99),
(34, 18, 1, 15, 29.99), (35, 18, 9, 15, 24.99),
(36, 19, 2, 10, 79.99), (37, 19, 10, 12, 49.99),
(38, 20, 3, 15, 59.99), (39, 20, 6, 15, 44.99),
(40, 21, 1, 20, 29.99), (41, 21, 4, 15, 34.99),
(42, 22, 7, 20, 19.99), (43, 22, 9, 12, 24.99),
(44, 23, 2, 10, 79.99), (45, 23, 6, 10, 44.99),
(46, 24, 5, 10, 99.99), (47, 24, 8, 10, 89.99),
(48, 25, 3, 15, 59.99), (49, 25, 10, 12, 49.99);


-- ─────────────────────────────────────────────
-- SQL QUERIES
-- ─────────────────────────────────────────────

-- Q1. List all customers from the United Kingdom, showing the newest sign-ups first.
SELECT
    id,
    name,
    email,
    country,
    created_at
FROM customers
WHERE country = 'United Kingdom'
ORDER BY created_at DESC;


-- Q2. For each customer, display name, email, and total amount spent on completed orders.
--     Sort by highest spenders first.
--     LEFT JOIN ensures customers with zero completed orders still appear (total = 0).
SELECT
    c.name,
    c.email,
    COALESCE(SUM(o.total_amount), 0) AS total_spent
FROM customers c
LEFT JOIN orders o
    ON o.customer_id = c.id
    AND o.status = 'completed'
GROUP BY c.id, c.name, c.email
ORDER BY total_spent DESC;


-- Q3. Find every product that has sold more than 100 units in total (across all orders).
--     Uses HAVING to filter aggregated totals after grouping.
SELECT
    p.name              AS product_name,
    SUM(oi.quantity)    AS total_units_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.id
GROUP BY p.id, p.name
HAVING SUM(oi.quantity) > 100
ORDER BY total_units_sold DESC;


-- Q4. Find all customers who have never placed a completed order.
--     Includes customers with no orders at all (handled by NOT IN subquery).
SELECT
    c.id,
    c.name,
    c.email,
    c.country
FROM customers c
WHERE c.id NOT IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE status = 'completed'
)
ORDER BY c.id;


-- Q5. Monthly revenue report — completed orders only, last 12 months.
--     STRFTIME extracts year-month; DATE('now','-12 months') sets the window.
SELECT
    STRFTIME('%Y-%m', created_at)   AS month,
    ROUND(SUM(total_amount), 2)     AS total_revenue
FROM orders
WHERE status = 'completed'
    AND created_at >= DATE('now', '-12 months')
GROUP BY STRFTIME('%Y-%m', created_at)
ORDER BY month ASC;
