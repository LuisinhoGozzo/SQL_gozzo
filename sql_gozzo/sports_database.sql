-- Database schema for Sports Store Project
-- File: sports_database.sql

DROP DATABASE IF EXISTS sports_database;

/* Initializing the Sports Database */
-- Create the database if it does not exist
CREATE DATABASE IF NOT EXISTS sports_database;

-- Use the database
USE sports_database;

-- Table users
CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    birth_date DATE NOT NULL,
    gender VARCHAR(50),
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active TINYINT(1) NOT NULL DEFAULT 1
);

-- Table categories
CREATE TABLE IF NOT EXISTS categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active TINYINT(1) NOT NULL DEFAULT 1
);

-- Table products
CREATE TABLE IF NOT EXISTS products (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED,
    name VARCHAR(255) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT UNSIGNED DEFAULT 0,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    FOREIGN KEY (category_id) REFERENCES categories (id)
);

-- Table sales
CREATE TABLE IF NOT EXISTS sales (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    sale_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_sale DECIMAL(10, 2) DEFAULT 0.00,
    registered_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    is_active TINYINT(1) NOT NULL DEFAULT 1,
    FOREIGN KEY (user_id) REFERENCES users (id)
);

-- Table sales_products
CREATE TABLE IF NOT EXISTS sales_products (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sale_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    price_at_sale DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales (id),
    FOREIGN KEY (product_id) REFERENCES products (id)
);

-- Bonus: Alter tables
SHOW CREATE TABLE products;

ALTER TABLE products
DROP FOREIGN KEY products_ibfk_1;

ALTER TABLE products
ADD CONSTRAINT fk_products_categories
FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE SET NULL ON UPDATE CASCADE;

SHOW CREATE TABLE sales_products;

ALTER TABLE sales_products
DROP FOREIGN KEY sales_products_ibfk_1;

ALTER TABLE sales_products
ADD CONSTRAINT fk_sales_products_sales 
FOREIGN KEY (sale_id) REFERENCES sales (id) ON DELETE CASCADE ON UPDATE CASCADE;

ALTER TABLE sales_products
DROP FOREIGN KEY sales_products_ibfk_2;

ALTER TABLE sales_products
ADD CONSTRAINT fk_sales_products_products 
FOREIGN KEY (product_id) REFERENCES products (id) ON DELETE CASCADE ON UPDATE CASCADE;

/* Insert sample data into the Sports Database */

-- Insert sample data for categories
INSERT INTO categories (name) 
VALUES ('Baseball'), ('Basquetball'), ('Tennis'), ('Football');

-- Insert sample data for users
INSERT INTO users (name, birth_date, gender) 
VALUES 
('Orlando Escalante', '1954-12-12', 'Male'),
('Mafer Bolivar', '1979-09-26', 'Female'),
('Edulfo Lira', '1970-12-23', 'Male'),
('Keilyn Chacon', '1988-09-18', 'Female');

-- Insert sample data for products
INSERT INTO products (category_id, name, price, stock) 
VALUES 
(1, 'Pro Baseball Bat', 130.00, 15),
(1, 'Chest Protector', 80.00, 5),
(1, 'Baseball Helmet', 70.00, 5),
(2, 'Spalding Basketball', 45.00, 10),
(3, 'Pro Tennis Racket', 60.00, 12),
(4, 'Football', 200.00, 20);

-- Insert sample data for sales
INSERT INTO sales (user_id, total_sale) 
VALUES 
(1, 245.00), -- Orlando ID 1
(2, 60.00), -- Mafer ID 2 
(3, 340.00), -- Edulfo ID 3
(4, 120.00); -- Keilyn ID 4

-- Insert sample data for sales_products
INSERT INTO sales_products (sale_id, product_id, quantity, price_at_sale) 
VALUES 
-- Orlando bought:
(1, 6, 1, 200.00), -- 1 football
(1, 4, 1, 45.00), -- 1 basketball
-- Mafer bought:
(2, 5, 1, 60.00), -- 1 racket
-- Edulfo bought:
(3, 2, 1, 80.00), -- 1 chest protector
(3, 1, 2, 130.00), -- 2 bats
-- Keilyn bought:
(4, 5, 2, 60.00); -- 2 rackets

/* Demonstration queries */
-- List all sales with their customer details and products purchased
SELECT 
    sales.id AS invoice_number,
    users.name AS customer_name,
    (YEAR(CURRENT_DATE) - YEAR(users.birth_date)) AS customer_age,
    GROUP_CONCAT(CONCAT(sales_products.quantity, 'x ', products.name) SEPARATOR ', ') AS items,    sales.total_sale AS grand_total
FROM sales
LEFT JOIN users ON sales.user_id = users.id
LEFT JOIN sales_products ON sales.id = sales_products.sale_id
LEFT JOIN products ON sales_products.product_id = products.id
GROUP BY sales.id;