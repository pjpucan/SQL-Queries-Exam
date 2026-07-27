# SQL Exam — Setup & Query Answers
**Author:** Patrick Pucan | **Date:** July 2026
**File:** `sql_queries_exam.sql`

---

## Table of Contents
1. [Database Schema](#database-schema)
2. [Setup Instructions](#setup-instructions)
3. [Query Answers](#query-answers)
   - [Q1 — UK Customers](#q1--uk-customers-newest-first)
   - [Q2 — Total Spent per Customer](#q2--total-spent-per-customer)
   - [Q3 — Products Sold Over 100 Units](#q3--products-sold-over-100-units)
   - [Q4 — Customers with No Completed Orders](#q4--customers-with-no-completed-orders)
   - [Q5 — Monthly Revenue Report](#q5--monthly-revenue-report)

---

## Database Schema

```
customers          products           orders                  order_items
──────────────     ──────────────     ──────────────────      ──────────────────
id (PK)            id (PK)            id (PK)                 id (PK)
name               name               customer_id (FK)        order_id (FK)
email              sku                status                  product_id (FK)
country            price              total_amount            quantity
created_at         stock_qty          created_at              unit_price
```

**Sample data included:**
- 14 customers (UK, US, AU, PH)
- 10 products
- 30 orders (completed, pending, refunded, cancelled)
- 49 order line items

---

## Setup Instructions

### Option 1 — MySQL / MariaDB (Terminal)

```bash
# Create the database
mysql -u root -p -e "CREATE DATABASE sql_queries_exam;"

# Import the file
mysql -u root -p sql_queries_exam < sql_queries_exam.sql
```

Then open a MySQL client and run queries from the bottom of the file.

---

## Query Answers

---

### Q1 — UK Customers (Newest First)

**Question:** List all customers from the United Kingdom, showing the newest sign-ups first.

**SQL:**
```sql
SELECT
    id,
    name,
    email,
    country,
    created_at
FROM customers
WHERE country = 'United Kingdom'
ORDER BY created_at DESC;
```

**Result:**

| id | name | email | country | created_at |
|----|------|-------|---------|------------|
| 14 | UK No Orders | uk.noorders@email.co.uk | United Kingdom | 2025-01-10 08:00:00 |
| 5 | Oliver Bennett | oliver.b@email.co.uk | United Kingdom | 2024-11-20 11:15:00 |
| 4 | Emma Watson | emma.w@email.co.uk | United Kingdom | 2024-08-05 08:45:00 |
| 3 | Liam Gallagher | liam.g@email.co.uk | United Kingdom | 2024-06-10 14:00:00 |
| 2 | Sophie Turner | sophie.t@email.co.uk | United Kingdom | 2024-03-22 10:30:00 |
| 1 | James Harrington | james.h@email.co.uk | United Kingdom | 2024-01-15 09:00:00 |

**Rows returned:** 6

---

### Q2 — Total Spent per Customer

**Question:** For each customer, display name, email, and total amount spent on completed orders. Sort by highest spenders first.

**SQL:**
```sql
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
```

**Result:**

| name | email | total_spent |
|------|-------|-------------|
| Emma Watson | emma.w@email.co.uk | 899.87 |
| James Harrington | james.h@email.co.uk | 669.90 |
| Jessica Williams | jessica.w@email.au | 649.90 |
| Michael Brown | michael.b@email.com | 599.92 |
| Liam Gallagher | liam.g@email.co.uk | 519.92 |
| Oliver Bennett | oliver.b@email.co.uk | 499.93 |
| Sarah Johnson | sarah.j@email.com | 489.93 |
| Patrick Pucan | pjpucan@email.com | 479.94 |
| Chris Thompson | chris.t@email.au | 469.93 |
| Sophie Turner | sophie.t@email.co.uk | 439.92 |
| John Smith | john.s@email.com | 339.95 |
| Maria Santos | maria.s@email.ph | 249.97 |
| No Orders Customer | noorders@email.com | 0.00 |
| UK No Orders | uk.noorders@email.co.uk | 0.00 |

**Rows returned:** 14 (all customers, including those with $0 spent)

> **Note:** `LEFT JOIN` ensures customers with no completed orders still appear. `COALESCE` converts NULL to 0.

---

### Q3 — Products Sold Over 100 Units

**Question:** Find every product that has sold more than 100 units in total (across all orders).

**SQL:**
```sql
SELECT
    p.name              AS product_name,
    SUM(oi.quantity)    AS total_units_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.id
GROUP BY p.id, p.name
HAVING SUM(oi.quantity) > 100
ORDER BY total_units_sold DESC;
```

**Result:**

| product_name | total_units_sold |
|--------------|-----------------|
| Classic White Tee | 145 |
| Wool Beanie | 105 |

**Rows returned:** 2

> **Note:** `HAVING` is used instead of `WHERE` because the filter is applied after aggregation (`SUM`).

---

### Q4 — Customers with No Completed Orders

**Question:** Find all customers who have never placed a completed order. This should include customers who have never placed any orders.

**SQL:**
```sql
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
```

**Result:**

| id | name | email | country |
|----|------|-------|---------|
| 13 | No Orders Customer | noorders@email.com | United States |
| 14 | UK No Orders | uk.noorders@email.co.uk | United Kingdom |

**Rows returned:** 2

> **Note:** Customer 13 has never placed any order. Customer 14 has placed orders but none with `completed` status. Both are correctly captured by the `NOT IN` subquery.

---

### Q5 — Monthly Revenue Report

**Question:** Produce a monthly revenue report (completed orders only) for the last 12 months, showing month and total revenue.

**SQL:**
```sql
SELECT
    DATE_FORMAT(created_at, '%Y-%m')        AS month,
    ROUND(SUM(total_amount), 2)             AS total_revenue
FROM orders
WHERE status = 'completed'
    AND created_at >= DATE_SUB(NOW(), INTERVAL 12 MONTH)
GROUP BY DATE_FORMAT(created_at, '%Y-%m')
ORDER BY month ASC;
```

**Result:**

| month | total_revenue |
|-------|---------------|
| 2025-08 | 349.94 |
| 2025-09 | 219.96 |
| 2025-10 | 89.99 |
| 2025-11 | 199.95 |
| 2025-12 | 329.94 |
| 2026-01 | 59.99 |
| 2026-02 | 449.93 |
| 2026-03 | 179.97 |
| 2026-04 | 259.96 |
| 2026-05 | 399.95 |
| 2026-06 | 379.95 |
| 2026-07 | 3,389.55 |

**Rows returned:** 12 (one per month for the past 12 months)

> **Note:** Only `completed` orders are included. `pending`, `refunded`, and `cancelled` orders are excluded. July 2026 shows the highest revenue because multiple orders were placed in the most recent month.
