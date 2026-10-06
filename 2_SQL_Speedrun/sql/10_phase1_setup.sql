
-- ============================================================
-- 10 — Phase 1 Setup: Bookstore Practice Database
-- A richer dataset for exercises
-- Run once against the `postgres` database
-- ============================================================

-- Drop and recreate for a clean slate
DROP DATABASE IF EXISTS bookstore_db;
CREATE DATABASE bookstore_db;

-- (Reconnect to bookstore_db before running the rest)

-- ============================================================
-- Run the following against `bookstore_db`
-- ============================================================

CREATE SCHEMA IF NOT EXISTS bookstore;

-- ── Authors ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.authors (
    author_id   SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    country     VARCHAR(50),
    birth_year  INT CHECK (birth_year BETWEEN 1800 AND 2020),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Books ──────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.books (
    book_id       SERIAL PRIMARY KEY,
    title         VARCHAR(200) NOT NULL,
    author_id     INT REFERENCES bookstore.authors(author_id),
    genre         VARCHAR(50),
    price         NUMERIC(8,2) CHECK (price >= 0),
    published_year INT CHECK (published_year BETWEEN 1800 AND 2025),
    in_stock      BOOLEAN DEFAULT TRUE,
    stock_count   INT DEFAULT 0 CHECK (stock_count >= 0),
    created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Customers ──────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.customers (
    customer_id SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    email       VARCHAR(100) UNIQUE,
    phone       VARCHAR(20),
    city        VARCHAR(50),
    country     VARCHAR(50),
    signup_date DATE DEFAULT CURRENT_DATE,
    loyalty_tier VARCHAR(20) CHECK (loyalty_tier IN ('bronze', 'silver', 'gold', 'platinum')),
    created_at  TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ── Orders ─────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.orders (
    order_id    SERIAL PRIMARY KEY,
    customer_id INT REFERENCES bookstore.customers(customer_id) ON DELETE CASCADE,
    order_date  TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status      VARCHAR(20) DEFAULT 'pending'
                CHECK (status IN ('pending', 'shipped', 'delivered', 'cancelled')),
    total_amount NUMERIC(10,2) DEFAULT 0
);

-- ── Order Items ────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id      INT REFERENCES bookstore.orders(order_id) ON DELETE CASCADE,
    book_id       INT REFERENCES bookstore.books(book_id),
    quantity      INT CHECK (quantity > 0),
    unit_price    NUMERIC(8,2) CHECK (unit_price >= 0)
);

-- ── Reviews ────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS bookstore.reviews (
    review_id   SERIAL PRIMARY KEY,
    book_id     INT REFERENCES bookstore.books(book_id) ON DELETE CASCADE,
    customer_id INT REFERENCES bookstore.customers(customer_id) ON DELETE CASCADE,
    rating      INT CHECK (rating BETWEEN 1 AND 5),
    comment     TEXT,
    review_date DATE DEFAULT CURRENT_DATE
);

-- ============================================================
-- Seed Data
-- ============================================================

-- ── Authors (15) ───────────────────────────────────────────
INSERT INTO bookstore.authors (first_name, last_name, country, birth_year) VALUES
('George',   'Orwell',       'UK',        1903),
('Jane',     'Austen',       'UK',        1775),
('Gabriel',  'Garcia Marquez','Colombia', 1927),
('Toni',     'Morrison',     'USA',       1931),
('Haruki',   'Murakami',     'Japan',     1949),
('Chimamanda','Ngozi Adichie','Nigeria',  1977),
('Fyodor',   'Dostoevsky',   'Russia',    1821),
('Virginia', 'Woolf',        'UK',        1882),
('Ernest',   'Hemingway',    'USA',       1899),
('Yuval',    'Harari',       'Israel',    1976),
('Ursula',   'Le Guin',      'USA',       1929),
('Italo',    'Calvino',      'Italy',     1923),
('Margaret', 'Atwood',       'Canada',    1939),
('Cormac',   'McCarthy',     'USA',       1933),
('Jorge',    'Luis Borges',  'Argentina', 1899);

-- ── Books (25) ─────────────────────────────────────────────
INSERT INTO bookstore.books (title, author_id, genre, price, published_year, in_stock, stock_count) VALUES
('1984',                             1,  'Dystopian',   18.99, 1949, TRUE,  15),
('Animal Farm',                      1,  'Satire',      12.50, 1945, TRUE,  8),
('Pride and Prejudice',              2,  'Romance',     14.99, 1813, TRUE,  12),
('Sense and Sensibility',            2,  'Romance',     13.75, 1811, FALSE, 0),
('One Hundred Years of Solitude',    3,  'Magical Realism', 21.99, 1967, TRUE, 7),
('Beloved',                          4,  'Historical',  16.99, 1987, TRUE,  5),
('Norwegian Wood',                   5,  'Fiction',     17.50, 1987, TRUE,  9),
('Kafka on the Shore',               5,  'Magical Realism', 19.99, 2002, FALSE, 0),
('Half of a Yellow Sun',             6,  'Historical',  15.99, 2006, TRUE,  11),
('Crime and Punishment',             7,  'Psychological', 22.50, 1866, TRUE, 6),
('The Brothers Karamazov',           7,  'Philosophical', 24.99, 1880, TRUE, 4),
('Mrs Dalloway',                     8,  'Modernist',   14.50, 1925, TRUE,  10),
('To the Lighthouse',                8,  'Modernist',   15.99, 1927, FALSE, 0),
('The Old Man and the Sea',          9,  'Fiction',     11.99, 1952, TRUE,  18),
('A Farewell to Arms',               9,  'War',         13.50, 1929, TRUE,  7),
('Sapiens',                          10, 'Non-fiction', 25.99, 2011, TRUE,  20),
('Homo Deus',                        10, 'Non-fiction', 26.50, 2015, TRUE,  14),
('The Left Hand of Darkness',        11, 'Sci-Fi',      18.99, 1969, TRUE,  6),
('The Dispossessed',                 11, 'Sci-Fi',      19.50, 1974, FALSE, 0),
('Invisible Cities',                 12, 'Fiction',     16.99, 1972, TRUE,  8),
('If on a winter''s night a traveler',12,'Metafiction', 17.50, 1979, TRUE,  5),
('The Handmaid''s Tale',             13, 'Dystopian',   16.50, 1985, TRUE,  13),
('Oryx and Crake',                   13, 'Sci-Fi',      18.50, 2003, TRUE,  9),
('The Road',                         14, 'Post-apocalyptic', 14.99, 2006, TRUE, 12),
('No Country for Old Men',           14, 'Thriller',    15.50, 2005, FALSE, 0);

-- ── Customers (20) ─────────────────────────────────────────
INSERT INTO bookstore.customers (first_name, last_name, email, phone, city, country, signup_date, loyalty_tier) VALUES
('Alice',   'Anderson', 'alice.a@example.com',   '555-0101', 'New York',   'USA',  '2023-01-15', 'gold'),
('Bob',     'Brown',    'bob.b@example.com',     '555-0102', 'Los Angeles','USA',  '2023-02-20', 'silver'),
('Carol',   'Clark',    'carol.c@example.com',   '555-0103', 'Chicago',    'USA',  '2023-03-10', 'bronze'),
('David',   'Davis',    'david.d@example.com',   NULL,       'Houston',    'USA',  '2023-04-05', 'gold'),
('Eve',     'Evans',    'eve.e@example.com',     '555-0105', 'Miami',      'USA',  '2023-05-12', 'silver'),
('Frank',   'Foster',   'frank.f@example.com',   '555-0106', 'Seattle',    'USA',  '2023-06-18', 'platinum'),
('Grace',   'Green',    'grace.g@example.com',   '555-0107', 'Boston',     'USA',  '2023-07-22', 'gold'),
('Henry',   'Hill',     'henry.h@example.com',   NULL,       'Portland',   'USA',  '2023-08-30', 'bronze'),
('Ivy',     'Irving',   'ivy.i@example.com',     '555-0109', 'Toronto',    'Canada','2023-09-14','silver'),
('Jack',    'Jackson',  'jack.j@example.com',    '555-0110', 'Vancouver',  'Canada','2023-10-08','gold'),
('Kate',    'King',     'kate.k@example.com',    '555-0111', 'London',     'UK',   '2023-11-01','platinum'),
('Leo',     'Lewis',    'leo.l@example.com',     '555-0112', 'Manchester', 'UK',   '2023-11-20','silver'),
('Mia',     'Miller',   'mia.m@example.com',     NULL,       'Paris',      'France','2023-12-05','gold'),
('Noah',    'Nelson',   'noah.n@example.com',    '555-0114', 'Berlin',     'Germany','2024-01-10','bronze'),
('Olivia',  'Owen',     'olivia.o@example.com',  '555-0115', 'Tokyo',      'Japan','2024-02-15','platinum'),
('Peter',   'Parker',   'peter.p@example.com',   '555-0116', 'Sydney',     'Australia','2024-03-20','silver'),
('Quinn',   'Quinn',    'quinn.q@example.com',   '555-0117', 'Dublin',     'Ireland','2024-04-25','gold'),
('Rachel',  'Reed',     'rachel.r@example.com',  NULL,       'Madrid',     'Spain','2024-05-30','bronze'),
('Sam',     'Smith',    'sam.s@example.com',     '555-0119', 'Rome',       'Italy','2024-06-15','silver'),
('Tina',    'Turner',   'tina.t@example.com',    '555-0120', 'Amsterdam',  'Netherlands','2024-07-20','gold');

-- ── Orders (40) ────────────────────────────────────────────
INSERT INTO bookstore.orders (customer_id, order_date, status, total_amount) VALUES
(1, '2024-01-10 10:00:00', 'delivered', 44.98),
(1, '2024-02-15 14:30:00', 'delivered', 33.48),
(1, '2024-03-20 09:15:00', 'delivered', 62.97),
(2, '2024-01-25 16:45:00', 'delivered', 25.99),
(2, '2024-03-01 11:20:00', 'cancelled', 0),
(3, '2024-02-05 13:00:00', 'delivered', 38.49),
(3, '2024-04-10 15:30:00', 'shipped',   51.98),
(4, '2024-01-30 12:00:00', 'delivered', 28.49),
(4, '2024-03-15 10:45:00', 'delivered', 46.98),
(4, '2024-05-20 14:00:00', 'pending',   19.50),
(5, '2024-02-20 09:30:00', 'delivered', 33.48),
(6, '2024-01-05 11:15:00', 'delivered', 78.97),
(6, '2024-02-10 16:00:00', 'delivered', 45.48),
(6, '2024-03-25 13:45:00', 'delivered', 33.99),
(6, '2024-04-30 10:20:00', 'delivered', 52.48),
(7, '2024-02-28 14:15:00', 'delivered', 37.48),
(8, '2024-03-05 11:30:00', 'delivered', 24.99),
(9, '2024-01-18 15:00:00', 'delivered', 41.98),
(9, '2024-04-22 12:45:00', 'delivered', 34.49),
(10,'2024-02-12 10:30:00', 'delivered', 62.47),
(10,'2024-04-15 14:00:00', 'shipped',   28.99),
(11,'2024-01-08 09:45:00', 'delivered', 89.96),
(11,'2024-02-14 13:30:00', 'delivered', 71.47),
(11,'2024-03-18 16:15:00', 'delivered', 55.98),
(11,'2024-04-25 11:00:00', 'delivered', 43.49),
(11,'2024-05-30 14:30:00', 'pending',   38.97),
(12,'2024-03-10 10:15:00', 'delivered', 34.99),
(13,'2024-02-25 12:30:00', 'delivered', 46.48),
(13,'2024-05-05 15:45:00', 'shipped',   57.47),
(14,'2024-04-02 09:00:00', 'delivered', 22.99),
(15,'2024-01-12 11:45:00', 'delivered', 95.46),
(15,'2024-02-18 14:15:00', 'delivered', 82.45),
(15,'2024-03-22 10:30:00', 'delivered', 67.48),
(15,'2024-04-28 13:00:00', 'delivered', 51.98),
(15,'2024-06-01 16:30:00', 'delivered', 44.99),
(16,'2024-03-12 10:00:00', 'delivered', 33.98),
(17,'2024-04-18 14:30:00', 'shipped',   28.49),
(18,'2024-05-22 11:15:00', 'pending',   24.99),
(19,'2024-06-10 10:45:00', 'delivered', 45.48),
(20,'2024-06-28 13:30:00', 'delivered', 38.99);

-- ── Order Items (~80) ──────────────────────────────────────
INSERT INTO bookstore.order_items (order_id, book_id, quantity, unit_price) VALUES
(1, 1,  2, 18.99),
(1, 2,  1, 12.50),
(2, 3,  1, 14.99),
(2, 14, 1, 11.99),
(2, 20, 1, 16.99),
(3, 1,  1, 18.99),
(3, 5,  1, 21.99),
(3, 22, 1, 16.50),
(4, 16, 1, 25.99),
(5, 1,  1, 18.99),
(6, 4,  1, 13.75),
(6, 6,  1, 16.99),
(6, 8,  1, 19.99),
(7, 16, 2, 25.99),
(8, 10, 1, 22.50),
(8, 14, 1, 11.99),
(9, 5,  2, 21.99),
(9, 15, 1, 13.50),
(10,18, 1, 19.50),
(11,17, 1, 26.50),
(11,14, 1, 11.99),
(12,1,  1, 18.99),
(12,16, 2, 25.99),
(13,20, 2, 16.99),
(13,14, 1, 11.99),
(14,10, 1, 22.50),
(14,22, 1, 16.50),
(15,16, 2, 25.99),
(16,12, 1, 14.50),
(16,14, 2, 11.99),
(17,11, 1, 24.99),
(18,2,  2, 12.50),
(18,17, 1, 16.99),
(19,3,  1, 14.99),
(19,14, 1, 11.99),
(19,15, 1, 13.50),
(20,16, 1, 25.99),
(20,7,  1, 17.50),
(20,18, 1, 18.99),
(21,1,  2, 18.99),
(21,5,  1, 21.99),
(21,16, 1, 25.99),
(22,9,  2, 15.99),
(22,11, 1, 24.99),
(22,13, 1, 14.50),
(23,16, 1, 25.99),
(23,14, 1, 11.99),
(23,18, 1, 18.99),
(24,10, 1, 22.50),
(24,14, 1, 11.99),
(25,16, 1, 25.99),
(25,13, 1, 14.50),
(26,6,  1, 16.99),
(26,14, 1, 11.99),
(27,10, 1, 22.50),
(27,14, 1, 11.99),
(27,19, 1, 13.99),
(28,16, 1, 25.99),
(28,17, 1, 26.50),
(29,11, 1, 24.99),
(30,14, 2, 11.99),
(31,1,  1, 18.99),
(31,16, 3, 25.99),
(32,5,  2, 21.99),
(32,18, 2, 18.99),
(33,10, 3, 22.50),
(34,16, 2, 25.99),
(35,22, 2, 16.50),
(35,14, 1, 11.99),
(36,3,  1, 14.99),
(36,14, 1, 11.99),
(37,11, 1, 24.99),
(37,14, 1, 11.99),
(38,18, 1, 18.99),
(39,16, 1, 25.99),
(39,13, 1, 14.50),
(40,10, 1, 22.50),
(40,14, 1, 11.99);

-- ── Reviews (~40) ──────────────────────────────────────────
INSERT INTO bookstore.reviews (book_id, customer_id, rating, comment, review_date) VALUES
(1,  1,  5, 'A masterpiece of dystopian fiction.', '2024-01-20'),
(1,  6,  5, 'Timeless and terrifying.',            '2024-02-10'),
(1,  11, 4, 'Brilliant, but heavy.',               '2024-03-15'),
(2,  1,  4, 'Short and sharp.',                    '2024-02-22'),
(3,  2,  5, 'My favourite Austen.',                '2024-03-01'),
(4,  3,  3, 'Good, but slow at times.',            '2024-04-15'),
(5,  6,  5, 'Magical realism at its finest.',      '2024-02-25'),
(6,  7,  4, 'Powerful and moving.',                '2024-03-20'),
(7,  9,  4, 'A beautiful, melancholic story.',     '2024-04-25'),
(8,  10, 3, 'Slow, but rewarding.',                '2024-05-10'),
(9,  11, 5, 'Extraordinary.',                      '2024-02-10'),
(10, 15, 5, 'Dostoevsky at his peak.',             '2024-02-20'),
(10, 19, 5, 'A must-read.',                        '2024-06-15'),
(11, 4,  4, 'Deep and philosophical.',             '2024-04-05'),
(12, 6,  5, 'Woolf writes like a dream.',          '2024-03-25'),
(13, 7,  4, 'Beautiful prose.',                    '2024-05-12'),
(14, 1,  4, 'Simple and profound.',                '2024-03-05'),
(14, 9,  5, 'Hemingway at his best.',              '2024-04-28'),
(15, 4,  3, 'Good, not his best.',                 '2024-06-01'),
(16, 6,  5, 'Fascinating history of us.',          '2024-02-15'),
(16, 11, 5, 'A page-turner.',                      '2024-03-28'),
(16, 15, 4, 'Insightful.',                         '2024-04-02'),
(17, 6,  4, 'Great follow-up.',                    '2024-03-25'),
(18, 10, 5, 'Le Guin is a genius.',                '2024-05-18'),
(19, 11, 4, 'Great sci-fi.',                       '2024-06-10'),
(20, 12, 5, 'Calvino is brilliant.',               '2024-04-01'),
(20, 18, 4, 'Beautifully strange.',                '2024-05-25'),
(21, 13, 4, 'Experimental and fun.',               '2024-05-15'),
(22, 6,  5, 'Terrifyingly relevant.',              '2024-03-10'),
(22, 11, 4, 'Atwood at her best.',                 '2024-04-20'),
(22, 15, 5, 'A modern classic.',                   '2024-05-05'),
(23, 13, 4, 'Solid sci-fi.',                       '2024-06-05'),
(24, 14, 5, 'Devastating.',                        '2024-04-15'),
(25, 17, 4, 'Tense and atmospheric.',              '2024-05-15'),
(24, 19, 5, 'The Road is unforgettable.',          '2024-06-20'),
(1,  19, NULL, 'Unknown at this time.',            '2024-06-25'),
(5,  8,  NULL, NULL,                               '2024-06-28'),
(16, 20, 5, 'Highly recommended.',                 '2024-06-30'),
(17, 12, 4, 'Great read.',                         '2024-06-30'),
(22, 3,  5, 'A must-read for everyone.',           '2024-06-30');