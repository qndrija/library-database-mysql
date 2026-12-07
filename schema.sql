DROP DATABASE IF EXISTS library_db;
CREATE DATABASE library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE library_db;

-- 1. Categories table
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

-- 2. Authors table
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    country VARCHAR(100),
    birth_year INT
);

-- 3. Members table
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(30),
    join_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- 4. Books table (depends on authors and categories)
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(200) NOT NULL,
    isbn VARCHAR(20) UNIQUE,
    publication_year INT,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    author_id INT NOT NULL,
    category_id INT NOT NULL,

    CONSTRAINT fk_books_author
        FOREIGN KEY (author_id) REFERENCES authors(author_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_books_category
        FOREIGN KEY (category_id) REFERENCES categories(category_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_copies
        CHECK (available_copies >= 0 AND available_copies <= total_copies)
);

-- 5. Loans table (depends on books and members)
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,

    CONSTRAINT fk_loans_book
        FOREIGN KEY (book_id) REFERENCES books(book_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_loans_member
        FOREIGN KEY (member_id) REFERENCES members(member_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_loan_dates
        CHECK (due_date >= loan_date)
);

-- ==========================================================
-- 6. INDEXES (Performance optimization)
-- ==========================================================

CREATE INDEX idx_loans_active_due
    ON loans (return_date, due_date);

CREATE INDEX idx_books_title
    ON books (title);

-- ==========================================================
-- 7. VIEW (Simplified reporting for active loans)
-- ==========================================================

CREATE OR REPLACE VIEW active_loans_view AS
SELECT
    l.loan_id,
    b.title AS book_title,
    CONCAT(a.first_name, ' ', a.last_name) AS author_name,
    CONCAT(m.first_name, ' ', m.last_name) AS member_name,
    m.email AS member_email,
    l.loan_date,
    l.due_date,
    CASE
        WHEN l.due_date < CURDATE() THEN 'Overdue'
        ELSE 'On Time'
    END AS status,
    GREATEST(DATEDIFF(CURDATE(), l.due_date), 0) AS days_overdue
FROM loans l
INNER JOIN books b ON l.book_id = b.book_id
INNER JOIN authors a ON b.author_id = a.author_id
INNER JOIN members m ON l.member_id = m.member_id
WHERE l.return_date IS NULL;

-- ==========================================================
-- 8. STORED PROCEDURE (Atomic book return workflow)
-- ==========================================================

DELIMITER //

CREATE PROCEDURE return_book(IN p_loan_id INT)
BEGIN
    DECLARE v_book_id INT;
    DECLARE v_return_date DATE;

    -- Fetch book_id and current return_date for the given loan
    SELECT book_id, return_date
    INTO v_book_id, v_return_date
    FROM loans
    WHERE loan_id = p_loan_id;

    -- Validate loan existence and status
    IF v_book_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: Loan ID does not exist.';
    ELSEIF v_return_date IS NOT NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Error: This book has already been returned.';
    ELSE
        START TRANSACTION;

        UPDATE loans
        SET return_date = CURDATE()
        WHERE loan_id = p_loan_id;

        UPDATE books
        SET available_copies = available_copies + 1
        WHERE book_id = v_book_id;

        COMMIT;
    END IF;
END //

DELIMITER ;