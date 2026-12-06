-- ==========================================================
-- LIBRARY MANAGEMENT SYSTEM - ANALYTICAL QUERIES
-- ==========================================================

USE library_db;

-- 1. List all books with their author's full name and category (INNER JOIN)
SELECT
    b.book_id,
    b.title,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    c.name AS category,
    b.publication_year,
    b.available_copies,
    b.total_copies
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
INNER JOIN categories c ON b.category_id = c.category_id
ORDER BY b.title;

-- 2. Find all currently borrowed books and who has them (WHERE return_date IS NULL)
SELECT
    l.loan_id,
    b.title AS book_title,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email,
    l.loan_date,
    l.due_date
FROM loans l
INNER JOIN books b ON l.book_id = b.book_id
INNER JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NULL
ORDER BY l.due_date ASC;

-- 3. Find overdue loans and calculate how many days late they are (CURDATE & DATEDIFF)
SELECT
    l.loan_id,
    b.title AS book_title,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.phone,
    l.due_date,
    DATEDIFF(CURDATE(), l.due_date) AS days_overdue
FROM loans l
INNER JOIN books b ON l.book_id = b.book_id
INNER JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NULL
  AND l.due_date < CURDATE()
ORDER BY days_overdue DESC;

-- 4. Rank members by total number of loans (GROUP BY & ORDER BY)
SELECT
    m.member_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    COUNT(l.loan_id) AS total_loans,
    SUM(CASE WHEN l.return_date IS NULL THEN 1 ELSE 0 END) AS currently_borrowed
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.first_name, m.last_name
ORDER BY total_loans DESC;

-- 5. Find active "power readers" with 3 or more total loans (GROUP BY + HAVING)
SELECT
    m.member_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email,
    COUNT(l.loan_id) AS total_loans
FROM members m
INNER JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.first_name, m.last_name, m.email
HAVING COUNT(l.loan_id) >= 3
ORDER BY total_loans DESC;

-- 6. Loan statistics per category: total books and total times borrowed (Multi-table LEFT JOIN + GROUP BY)
SELECT
    c.name AS category_name,
    COUNT(DISTINCT b.book_id) AS distinct_books,
    COUNT(l.loan_id) AS total_loans
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY c.category_id, c.name
HAVING COUNT(DISTINCT b.book_id) > 0
ORDER BY total_loans DESC;

-- 7. Find books that have NEVER been borrowed (LEFT JOIN + IS NULL anti-join pattern)
SELECT
    b.book_id,
    b.title,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    b.publication_year
FROM books b
INNER JOIN authors a ON b.author_id = a.author_id
LEFT JOIN loans l ON b.book_id = l.book_id
WHERE l.loan_id IS NULL;

-- 8. Find books borrowed MORE times than the average book (Scalar Subquery in HAVING)
SELECT
    b.book_id,
    b.title,
    COUNT(l.loan_id) AS times_borrowed
FROM books b
INNER JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) > (
    SELECT AVG(loan_count)
    FROM (
        SELECT COUNT(*) AS loan_count
        FROM loans
        GROUP BY book_id
    ) AS book_loan_counts
)
ORDER BY times_borrowed DESC;

-- 9. Find members who currently hold at least one overdue book (Correlated Subquery with EXISTS)
SELECT
    m.member_id,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email,
    m.phone
FROM members m
WHERE EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.member_id = m.member_id
      AND l.return_date IS NULL
      AND l.due_date < CURDATE()
);

-- 10. Top 3 most popular authors based on total book loans (Multi-JOIN + LIMIT)
SELECT
    a.author_id,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    a.country,
    COUNT(l.loan_id) AS total_loans
FROM authors a
INNER JOIN books b ON a.author_id = b.author_id
INNER JOIN loans l ON b.book_id = l.book_id
GROUP BY a.author_id, a.first_name, a.last_name, a.country
ORDER BY total_loans DESC
LIMIT 3;