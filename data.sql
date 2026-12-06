-- ==========================================================
-- LIBRARY MANAGEMENT SYSTEM - SAMPLE DATA
-- ==========================================================

USE library_db;

-- 1. Insert Categories (5 categories)
INSERT INTO categories (name, description) VALUES
('Science Fiction', 'Speculative fiction dealing with futuristic concepts, space, and technology'),
('Classic Literature', 'Enduring works of literary merit across eras'),
('Computer Science', 'Software engineering, algorithms, databases, and systems architecture'),
('History & Philosophy', 'Historical analyses, biographies, and philosophical treatises'),
('Fantasy', 'Mythological, magical, and epic worldbuilding fiction');

-- 2. Insert Authors (7 authors)
INSERT INTO authors (first_name, last_name, country, birth_year) VALUES
('Frank', 'Herbert', 'United States', 1920),
('Cormac', 'McCarthy', 'United States', 1933),
('Ivo', 'Andrić', 'Serbia', 1892),
('Robert', 'Martin', 'United States', 1952),
('George', 'Orwell', 'United Kingdom', 1903),
('Fyodor', 'Dostoevsky', 'Russia', 1821),
('Martin', 'Kleppmann', 'United Kingdom', 1983);

-- 3. Insert Members (6 members)
INSERT INTO members (first_name, last_name, email, phone, join_date, is_active) VALUES
('Andrija', 'Petrović', 'andrija.petrovic@example.com', '+381601112233', '2025-09-10', TRUE),
('Danijel', 'Jovanović', 'danijel.jovanovic@example.com', '+381612223344', '2025-10-05', TRUE),
('Sara', 'Nikolić', 'sara.nikolic@example.com', '+381623334455', '2025-11-12', TRUE),
('Milan', 'Kovačević', 'milan.kovacevic@example.com', '+381634445566', '2026-01-15', TRUE),
('Jelena', 'Stojanović', 'jelena.stojanovic@example.com', '+381645556677', '2026-02-20', TRUE),
('Nikola', 'Đorđević', 'nikola.djordjevic@example.com', '+381656667788', '2025-06-01', FALSE);

-- 4. Insert Books (12 books)
INSERT INTO books (title, isbn, publication_year, total_copies, available_copies, author_id, category_id) VALUES
('Dune', '978-0441172719', 1965, 4, 2, 1, 1),
('Dune Messiah', '978-0441172696', 1969, 3, 2, 1, 1),
('Blood Meridian', '978-0679728757', 1985, 2, 1, 2, 2),
('The Road', '978-0307387899', 2006, 3, 3, 2, 1),
('Na Drini ćuprija', '978-8652116225', 1945, 5, 4, 3, 2),
('Prokleta avlija', '978-8652118830', 1954, 3, 3, 3, 2),
('Clean Code', '978-0132350884', 2008, 4, 2, 4, 3),
('Clean Architecture', '978-0134494166', 2017, 2, 2, 4, 3),
('1984', '978-0451524935', 1949, 5, 3, 5, 1),
('Animal Farm', '978-0451526342', 1945, 4, 4, 5, 2),
('Crime and Punishment', '978-0140449136', 1866, 3, 2, 6, 2),
('Designing Data-Intensive Applications', '978-1449373320', 2017, 3, 1, 7, 3);

-- 5. Insert Loans (16 loans: returned, active, and overdue)
INSERT INTO loans (book_id, member_id, loan_date, due_date, return_date) VALUES
-- Returned loans (completed history)
(1, 1, '2026-09-01', '2026-09-15', '2026-09-12'),
(7, 1, '2026-09-20', '2026-10-04', '2026-10-02'),
(5, 2, '2026-09-25', '2026-10-09', '2026-10-08'),
(9, 3, '2026-10-01', '2026-10-15', '2026-10-14'),
(11, 4, '2026-10-05', '2026-10-19', '2026-10-21'),
(12, 1, '2026-10-10', '2026-10-24', '2026-10-20'),
(3, 2, '2026-10-15', '2026-10-29', '2026-10-27'),
(8, 5, '2026-11-01', '2026-11-15', '2026-11-12'),

-- Currently borrowed & overdue (return_date IS NULL, due_date < '2026-12-06')
(1, 2, '2026-11-10', '2026-11-24', NULL),
(7, 3, '2026-11-12', '2026-11-26', NULL),
(12, 4, '2026-11-15', '2026-11-29', NULL),

-- Currently borrowed & still within due date (return_date IS NULL, due_date >= '2026-12-06')
(1, 1, '2026-11-28', '2026-12-12', NULL),
(2, 1, '2026-11-30', '2026-12-14', NULL),
(3, 5, '2026-12-01', '2026-12-15', NULL),
(5, 3, '2026-12-02', '2026-12-16', NULL),
(7, 2, '2026-12-03', '2026-12-17', NULL),
(9, 4, '2026-12-04', '2026-12-18', NULL),
(9, 5, '2026-12-05', '2026-12-19', NULL),
(11, 1, '2026-12-05', '2026-12-19', NULL),
(12, 2, '2026-12-06', '2026-12-20', NULL);