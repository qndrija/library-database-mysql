CREATE DATABASE library_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;


USE library_db;

--Categories Table
CREATE TABLE categories(
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    name varchar(100) not null unique,
    description text
);

--Authors table
CREATE TABLE authors(
    author_id INT AUTO_INCREMENT PRIMARY KEY,

);