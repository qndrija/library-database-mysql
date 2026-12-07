# Library Management System — Relational Database (MySQL)

A normalized relational database schema and analytical SQL query suite designed for a library management system using **MySQL 8.0+**.

## Entity-Relationship (ER) Diagram

![ER Diagram](./er_diagram.png)

## Database Architecture

The schema consists of **5 normalized tables** enforcing referential integrity (`FOREIGN KEY` constraints with `ON DELETE RESTRICT` and `ON UPDATE CASCADE`) and domain validation (`CHECK` constraints):

* **`categories`** — Book genres and subject classifications (`UNIQUE` category names).
* **`authors`** — Author biographical details (name, country, birth year).
* **`members`** — Library patrons with unique email validation, join dates, and active membership status.
* **`books`** — Core catalog linking titles to `authors` and `categories`, tracking `total_copies` vs. `available_copies` with a `CHECK` constraint preventing negative or excess stock.
* **`loans`** — Transactional borrowing records linking `books` and `members`, tracking `loan_date`, `due_date`, and `return_date` (`NULL` indicates an active loan).

## Database Objects & Features

* **Performance Indexes (`schema.sql`):**
  * `idx_loans_active_due` composite index on `(return_date, due_date)` to optimize overdue and active loan lookups.
  * `idx_books_title` index on `(title)` for fast catalog search.
* **Reporting View (`active_loans_view`):**
  * Joins `loans`, `books`, `authors`, and `members` to provide a real-time dashboard of currently borrowed books, automatically flagging overdue items and calculating `days_overdue`.
* **Stored Procedure (`return_book`):**
  * Executes an atomic transaction (`START TRANSACTION` / `COMMIT`) that validates the loan ID, records `CURDATE()` as `return_date`, and increments `available_copies` in `books`.
* **Analytical Queries (`queries.sql`):**
  * 10 production-style queries demonstrating multi-table `INNER JOIN` and `LEFT JOIN`, `GROUP BY`, `HAVING`, conditional aggregation (`CASE WHEN`), date arithmetic (`DATEDIFF`, `CURDATE`), anti-joins (`IS NULL`), and correlated/scalar subqueries (`EXISTS`, `AVG`).

## Project Structure

```text
library-database-mysql/
├── er_diagram.png   # Visual Entity-Relationship diagram
├── schema.sql       # Database creation, 5 tables, constraints, indexes, view, and stored procedure
├── data.sql         # Sample dataset (categories, authors, members, books, and 20 historical/active/overdue loans)
├── queries.sql      # 10 analytical SQL queries
└── README.md        # Project documentation