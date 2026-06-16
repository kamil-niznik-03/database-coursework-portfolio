-- Lab 1

/*
Source Server         : DB Tests
Source Server Type    : PostgreSQL
Source Host           : localhost:5433
Source Catalog        : dbprin_lab1
Target Server Type    : PostgreSQL
Target Server Version : 140004

Date: 22/07/2022 13:49:53
 */
-- ----------------------------
-- Table structure for artist
-- ----------------------------
DROP TABLE
  IF EXISTS artist;

CREATE TABLE
  artist (
    artist_id serial PRIMARY KEY NOT NULL,
    artist_name VARCHAR (50) NOT NULL,
    artist_city VARCHAR (30) NOT NULL,
    artist_country CHAR (2) NOT NULL
  );

-- ----------------------------
-- Records of artist
-- ----------------------------
INSERT INTO
  artist (artist_name, artist_city, artist_country)
VALUES
  ('Michael ', 'Portsmouth', 'UK'),
  ('Sarah', 'Seattle', 'US'),
  ('Lolo', 'Prague', 'CZ'),
  ('Joline', 'Warsaw', 'PL'),
  ('John', 'London', 'UK'),
  ('Paul', 'Paris', 'FR'),
  ('George', 'Berlin', 'DE'),
  ('Ringo', 'Liverpool', 'UK');

-- ----------------------------
-- Table structure for artwork
-- ----------------------------
DROP TABLE
  IF EXISTS artwork;

CREATE TABLE
  artwork (
    artwork_id serial PRIMARY KEY NOT NULL,
    work_title VARCHAR (100) NOT NULL,
    price NUMERIC (6, 2) NOT NULL
  );

-- ----------------------------
-- Records of artwork
-- ----------------------------
INSERT INTO
  artwork (work_title, price)
VALUES
  ('My lovely song', 200.00),
  ('Lady in the sun', 250.00),
  ('Night street', 150.00),
  ('Colours of the Sky', 230.00),
  ('Long road to home', 150.00),
  ('The moon', 145.00),
  ('Time', 1001.00),
  ('Walking in the rain', 500.00),
  ('Reflection', 40.00),
  ('The war', 1.00),
  ('Last summer', 245.00),
  ('Remember', 710.00),
  ('Rainbow', 900.00);

-- ----------------------------
-- Table structure for creates
-- ----------------------------
DROP TABLE
  IF EXISTS creates;

CREATE TABLE
  creates (
    artist_id INTEGER NOT NULL,
    artwork_id INTEGER NOT NULL,
    CONSTRAINT fk1_artist FOREIGN KEY (artist_id) REFERENCES artist (artist_id),
    CONSTRAINT fk2_artwork FOREIGN KEY (artwork_id) REFERENCES artwork (artwork_id)
  );

-- ----------------------------
-- Records of creates
-- ----------------------------
INSERT INTO
  creates (artist_id, artwork_id)
VALUES
  (1, 1),
  (1, 2),
  (1, 12),
  (2, 3),
  (3, 4),
  (3, 5),
  (4, 6),
  (5, 7),
  (5, 8),
  (6, 9),
  (6, 10),
  (6, 11),
  (7, 2),
  (7, 5),
  (7, 12),
  (8, 5),
  (8, 10),
  (8, 13);

-- ----------------------------
-- Table structure for customer
-- ----------------------------
DROP TABLE
  IF EXISTS customer;

CREATE TABLE
  customer (
    cust_id serial PRIMARY KEY NOT NULL,
    cust_name VARCHAR (50) NOT NULL,
    cust_city VARCHAR (30) NOT NULL,
    cust_country CHAR (2) NOT NULL
  );

-- ----------------------------
-- Records of customer
-- ----------------------------
INSERT INTO
  customer (cust_name, cust_city, cust_country)
VALUES
  ('Harry', 'Liverpool ', 'UK'),
  ('Margaret', 'Chicago', 'US'),
  ('Sally', 'London ', 'UK'),
  ('Mary', 'Paris ', 'FR'),
  ('John', 'Berlin ', 'DE'),
  ('Paul', 'Warsaw ', 'PL'),
  ('Michael', 'Portsmouth ', 'UK'),
  ('Sarah', 'Seattle ', 'US'),
  ('Adda', 'Rome', 'IT');

  -- ----------------------------
-- Table structure for purchase
-- ----------------------------
DROP TABLE
  IF EXISTS purchase;

CREATE TABLE
  purchase (
    cust_id INTEGER NOT NULL,
    artwork_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL,
    CONSTRAINT fk3_customer FOREIGN KEY (cust_id) REFERENCES customer (cust_id),
    CONSTRAINT fk4_artwork FOREIGN KEY (artwork_id) REFERENCES artwork (artwork_id)
  );

-- ----------------------------
-- Records of purchase
-- ----------------------------
INSERT INTO
  purchase (cust_id, artwork_id, quantity)
VALUES
  (1, 1, 4),
  (1, 2, 2),
  (2, 3, 2),
  (3, 4, 3),
  (3, 5, 2),
  (3, 6, 1),
  (4, 8, 1),
  (4, 9, 1),
  (4, 10, 1),
  (5, 11, 1),
  (5, 12, 1),
  (6, 13, 1),
  (7, 5, 3),
  (6, 2, 1),
  (6, 3, 3),
  (6, 5, 2),
  (5, 9, 7),
  (6, 12, 1),
  (7, 13, 2),
  (7, 9, 4),
  (7, 7, 2),
  (7, 2, 1);

-- Question 8: Find the name of the artist who has created the Artwork titled 'Rainbow'.

SELECT
  a.artist_name AS "Artist Name"
FROM
  artist a 
  JOIN creates c ON a.artist_id = c.artist_id
  JOIN artwork art ON c.artwork_id = art.artwork_id
WHERE
  art.work_title = 'Rainbow';

-- Question 9: Find the titles of the Artworks created by 'Lolo'.

SELECT
  art.work_title AS "Artwork Title"
FROM
  artwork art
  JOIN creates c ON art.artwork_id = c.artwork_id
  JOIN artist a ON c.artist_id = a.artist_id
WHERE
  a.artist_name = 'Lolo';

-- Questioin 10: Find the names of customers who have not bought an artwork priced more than £200. List the
-- customer name, artwork title and the price. Add the £ sign to the output and order on price from lowest
-- to highest.

SELECT
  cust.cust_name AS "Customer Name",
  art.work_title AS "Artwork Title",
  CONCAT('£', art.price) AS "Price"
FROM
  customer cust
  JOIN purchase p ON cust.cust_id = p.cust_id
  JOIN artwork art ON p.artwork_id = art.artwork_id
WHERE
  art.price > 200
ORDER BY
  art.price ASC;

-- Lab 2

-- Question 7: Open your VM and create a new database (lab2). You are fiven the following data dictionary.
--
-- (see worksheet)

CREATE DATABASE dbprin_lab2;

CREATE TABLE
    animal_type(
        animal_type_id SERIAL PRIMARY KEY NOT NULL,
        common_name VARCHAR(50) NOT NULL UNIQUE,
        scientific_name VARCHAR(150) NOT NULL,
        conservation_status VARCHAR(50) NOT NULL
    );

CREATE TABLE
    menagerie(
        menagerie_id SERIAL PRIMARY KEY NOT NULL,
        common_name VARCHAR(50) NOT NULL,
        date_acquired DATE NOT NULL,
        gender CHAR(1) NOT NULL,
        acquired_from VARCHAR(250) NOT NULL,
        name VARCHAR(50) NOT NULL,
        notes TEXT,
        FOREIGN KEY (common_name) REFERENCES animal_type(common_name)
    );

INSERT INTO
    animal_type(common_name, scientific_name, conservation_status)
VALUES
 ('Bengal Tiger', 'Panthera tigris tigris', 'Endagered'),
 ('Arctic Wolf', 'Canis lupus arctos', 'Least Concern');

INSERT INTO
    menagerie(common_name, date_acquired, gender, acquired_from, name, notes)
VALUES
 ('Bengal Tiger', '2011-07-14', 'F', 'Dhaka Zoo', 'Ariel', 'Healthy coat at last exam'),
 ('Arctic Wolf', '2008-09-30', 'F', 'National Zoo', 'Freddy', 'Strong appetite.'),
 ('Bengal Tiger', '2006-06-01', 'M', 'Scotland Zoo', 'Spark', 'Likes to play'),
 ('Arctic Wolf', '2007-06-12', 'F', 'Southampton National Park', 'Mia', 'Does not like sun');

-- Question 8:

SELECT
    ani.common_name AS "Common Name",
    ani.scientific_name AS "Scientific Name",
    men.name AS "Animal Name",
    men.date_acquired AS "Date Acquired",
    ani.conservation_status AS "Conservation Status"
FROM
    animal_type ani 
    JOIN menagerie men ON ani.common_name = men.common_name
WHERE
    ani.conservation_status = 'Endagered';

-- Lab 3

-- Question 1

CREATE DATABASE dbrpin_lab3;

CREATE TABLE
    language (
        language_id SERIAL PRIMARY KEY NOT NULL,
        language_name VARCHAR(50) NOT NULL
    );

CREATE TABLE
    actor (
        actor_id SERIAL PRIMARY KEY NOT NULL,
        actor_first_name VARCHAR(50) NOT NULL,
        actor_last_name VARCHAR(50) NOT NULL
    );

CREATE TABLE
    category (
        category_id SERIAL PRIMARY KEY NOT NULL,
        category_name VARCHAR(50) NOT NULL
    );

CREATE TABLE
    film (
        film_id SERIAL PRIMARY KEY NOT NULL,
        language_id INT NOT NULL,
        original_language_id INT NOT NULL,
        film_name VARCHAR(50) NOT NULL,
        CONSTRAINT fk1_language FOREIGN KEY (language_id) REFERENCES language (language_id),
        CONSTRAINT fk2_original_language FOREIGN KEY (original_language_id) REFERENCES language (language_id)
    );

CREATE TABLE
    film_actor (
        film_id INT NOT NULL,
        actor_id INT NOT NULL,
        CONSTRAINT fk3_film FOREIGN KEY (film_id) REFERENCES film (film_id),
        CONSTRAINT fk4_actor FOREIGN KEY (actor_id) REFERENCES actor (actor_id)
    );

CREATE TABLE
    film_category (
        film_id INT PRIMARY KEY NOT NULL,
        category_id INT NOT NULL,
        CONSTRAINT fk5_film FOREIGN KEY (film_id) REFERENCES film (film_id),
        CONSTRAINT fk6_category FOREIGN KEY (category_id) REFERENCES category (category_id)
    );

INSERT INTO
    language (language_name)
VALUES
    ('Polish'),
    ('English'),
    ('French'),
    ('Chinese'),
    ('Spanish');

INSERT INTO
    actor (actor_first_name, actor_last_name)
VALUES
    ('John', 'Doe'),
    ('Emma', 'Watson'),
    ('Robert', 'Smith'),
    ('Sophia', 'Johnson'),
    ('Michael', 'Brown'),
    ('Olivia', 'Williams'),
    ('David', 'Jones'),
    ('Emily', 'Davis'),
    ('James', 'Miller'),
    ('Ava', 'Wilson');

INSERT INTO
    category (category_name)
VALUES
    ('Comedy'),
    ('Action'),
    ('Horror'),
    ('Rom-Com');

INSERT INTO
    film (language_id, original_language_id, film_name)
VALUES
    (1, 2, 'The Lost Journey'),
    (3, 1, 'Echoes of Silence'),
    (2, 4, 'Shadows of the Past'),
    (5, 3, 'Beyond the Horizon'),
    (4, 5, 'Whispers of the Wind'),
    (2, 3, 'Rising Dawn'),
    (1, 5, 'Echoes of Eternity'),
    (4, 2, 'Midnight Shadows'),
    (3, 4, 'Whispers of the Heart'),
    (5, 1, 'The Last Frontier');

INSERT INTO
    film_actor (film_id, actor_id)
VALUES
    (1, 1),
    (1, 2),
    (2, 3),
    (2, 4),
    (3, 5),
    (3, 6),
    (4, 7),
    (4, 8),
    (5, 9),
    (5, 10),
    (6, 1),
    (6, 3),
    (7, 2),
    (7, 4),
    (8, 5),
    (8, 7),
    (9, 6),
    (9, 8),
    (10, 9),
    (10, 10);

INSERT INTO
    film_category (film_id, category_id)
VALUES
    (1, 2),
    (2, 1),
    (3, 3),
    (5, 2),
    (6, 1),
    (7, 3),
    (8, 4),
    (9, 2),
    (10, 1); 

-- Select: All films in both Polish and English

SELECT
    f.film_name AS "Film",
    l1.language_name AS "Original Language",
    l2.language_name AS "Language"
FROM
    film f
    JOIN language l1 ON f.original_language_id = l1.language_id
    JOIN language l2 ON f.language_id = l2.language_id
WHERE
    (l1.language_name = 'Polish' AND l2.language_name = 'English')
    OR (l1.language_name = 'English' AND l2.language_name = 'Polish');

-- Insert: New Insert

INSERT INTO 
    film (language_id, original_language_id, film_name)
VALUES 
    (1, 2, 'The Great Escape'),
    (3, 1, 'Lost in Translation'),
    (2, 3, 'Inception');

-- Update: New Update

UPDATE film
SET film_name = 'The Grand Escape'
WHERE film_name = 'The Great Escape';

-- Delete: New Delete

DELETE FROM language
WHERE language_name = 'Portuguese';

-- Lab 5

-- Question 1:

SELECT
  movie_id AS "Movie ID",
  movie_title AS "Movie_Title", -- Quotation Marks & Comma
  movie_lang AS 'LANGUAGE',
  cat_name AS "Category"
FROM
  movie
  INNER JOIN category ON movie.movie_id = category.movie_id -- ON 
WHERE
  movie_title = 'ALADDIN CALENDAR'; -- Missing ; & Apostrophes

-- Question 2:

-- Question 3:

\dv

-- Question 4: 68 Rows


EXPLAIN ANALYZE
SELECT
    m.title AS "Movie Title",
    c.name AS "Category"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
WHERE
    c.name = 'Documentary'
ORDER BY
    "Movie Title" ASC;

--Planning Time: 285.968ms
--Execution Time: 21.629ms

EXPLAIN ANALYZE   
SELECT
    m.title AS "Movie Title",
    c.name AS "Category"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
WHERE
    c.category_id = 6
ORDER BY
    "Movie Title" ASC;

--Planning Time: 0.372ms
--Execution Time: 0.885ms

-- Question 5: 

SELECT
    m.title AS "Movie Title",
    l.name AS "Original Language",
    m.release_year AS "Release Year"
FROM
    movie m 
    JOIN language l ON m.original_language_id = l.language_id
WHERE
    l.name = 'Italian'
ORDER BY
    m.release_year ASC,
    m.title ASC;

-- Question 6:

SELECT
    c.name AS "Category",
    l.name AS "Original Language",
    COUNT(m.movie_id) AS "Number of Movies"
FROM
    movie m 
    JOIN language l ON m.original_language_id = l.language_id
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
GROUP BY
    "Original Language",
    "Category"
ORDER BY
    "Category" ASC,
    "Original Language" ASC;

-- Lab 6

-- Question 1:

UPDATE 
    ADDRESS
SET 
    phone = '02392844444'
WHERE 
    address_id = 100;

-- Question 2:

EXPLAIN
SELECT
    *
FROM
    ADDRESS
WHERE
    phone = '02392844444';


-- Question 3:

CREATE INDEX idx_phone ON ADDRESS(phone);

-- Question 4:

EXPLAIN
SELECT
    *
FROM
    ADDRESS
WHERE
    phone = '02392844444';

-- Question 5:

DROP INDEX idx_phone;

-- Question 6:

CREATE VIEW customer_details AS
SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS "Customer",
    CONCAT(c.email, '|', a.phone) AS "Contact Details",
    CONCAT(a.address, ' ', a.address2) AS "Customer Address",
    ci.city AS "Customer City",
    co.country AS "Customer Country"
FROM
    customer c 
    JOIN address a ON c.address_id = a.address_id
    JOIN city ci ON a.city_id = ci.city_id
    JOIN country co ON ci.country_id = co.country_id
ORDER BY
    "Customer Country",
    "Customer City";

-- Question 7:

SELECT
    c.city_id AS "City ID",
    c.city AS "City Name"
FROM
    city c
WHERE
    c.country_id = (
        SELECT
            co.country_id
        FROM
            country co
        WHERE
            co.country = 'United Kingdom'
    )
ORDER BY
    "City ID" ASC;


-- Question 8:

SELECT
    c.city_id AS "City ID",
    c.city AS "City Name",
    co.country AS "Country Name"
FROM
    city c
    JOIN country co ON c.country_id = co.country_id
WHERE
    co.country IN ('United Kingdom', 'France')
ORDER BY
    "Country Name" ASC, 
    "City ID" ASC;

-- Challange:
-- Question 1:

SELECT
    CONCAT(c.first_name, ' ', c.last_name) AS "Customer",
    c.email AS "Customer Email"
FROM
    customer c
    JOIN rental r ON r.customer_id = c.customer_id
    JOIN inventory i ON i.inventory_id = r.inventory_id
    JOIN movie m ON m.movie_id = i.movie_id
    JOIN movie_category mc ON mc.movie_id = m.movie_id
    JOIN category ca ON ca.category_id = mc.category_id

SELECT DISTINCT
    CONCAT(c.first_name, ' ', c.last_name) AS "Customer",
    c.email AS "Customer Email"
FROM
    customer c
    JOIN rental r ON r.customer_id = c.customer_id
    JOIN inventory i ON i.inventory_id = r.inventory_id
    JOIN movie m ON m.movie_id = i.movie_id
    JOIN movie_category mc ON mc.movie_id = m.movie_id
    JOIN category ca ON ca.category_id = mc.category_id
WHERE
    ca.category_id IN (
        SELECT 
            ca.category_id
        FROM category
        WHERE 
            name = 'Action'
    )
ORDER BY
    "Customer" ASC;

-- Lab 7

--Question 1

CREATE ROLE junior_analyst WITH LOGIN PASSWORD 'testPassword2024!';

psql -h localhost -p 5432 -U junior_analyst -d movie_rental

SELECT * FROM staff;

GRANT SELECT ON TABLE staff TO junior_analyst;

SELECT * FROM staff;

--Question 2

CREATE ROLE cashier WITH LOGIN PASSWORD 'testPassword2024!';

psql -h localhost -p 5432 -U cashier -d movie_rental

GRANT SELECT ON TABLE payment_p2022_01 TO cashier;
GRANT INSERT ON TABLE payment_p2022_01 TO cashier;

GRANT USAGE, SELECT ON SEQUENCE payment_p2022_01_payment_id_seq TO cashier;

INSERT INTO payment_p2022_01(customer_id, staff_id, rental_id, amount, payment_date) VALUES 
    (1, 1, 1, 5.99, CURRENT_TIMESTAMP);

--Question 3

SELECT * FROM rental;

GRANT INSERT, SELECT ON rental TO cashier;

INSERT INTO rental (rental_id, rental_date, inventory_id, customer_id, return_date, staff_id, last_update) VALUES 
    (17000, CURRENT_DATE,  1,  1, NULL, 1, CURRENT_TIMESTAMP);

--see if the insert was made (you should have the today date)
SELECT * FROM rental WHERE rental_id = 17000;

DELETE FROM rental WHERE rental_id = 17000;

GRANT DELETE ON rental TO cashier;

--Question 4

CREATE ROLE manager WITH LOGIN PASSWORD 'testPassword2024!';

psql -h localhost -p 5432 -U manager -d movie_rental

GRANT INSERT, SELECT, DELETE, UPDATE ON TABLE country TO manager WITH GRANT OPTION;

CREATE ROLE sales WITH LOGIN PASSWORD 'testPassword2024!';

GRANT UPDATE, SELECT ON TABLE country to sales;

psql -h localhost -p 5432 -U sales -d movie_rental

UPDATE country SET last_update = NOW() WHERE country_id = 102; 

--Question 5

CREATE VIEW customer_view AS SELECT * FROM customer;

GRANT SELECT ON customer_view TO sales;

SELECT * FROM customer; 
SELECT * FROM customer_view;

--Question 6

INSERT INTO staff (staff_id, first_name, last_name, address_id, email, store_id,      active, username, password, last_update, picture) VALUES 
    (3, 'Val','Adam', 5,'val.adam@sakilastaff.com', 1,'t', 'valadam',     '8cb2237d0679ca88db6464eac60da96345513964', CURRENT_TIMESTAMP, NULL);

CREATE ROLE admin WITH LOGIN PASSWORD 'testPassword2024!' CREATEROLE;

CREATE ROLE val WITH LOGIN PASSWORD 'testPassword2024!';
GRANT admin to val;

--Question 7

-- Lab 8

--Question 1

SELECT
    a.actor_id AS "Actor ID",
    a.first_name AS "Actor First Name",
    a.last_name AS "Actor Last Name"
FROM
    actor a
WHERE
    a.first_name ILIKE 'Scarlett';

--Question 2

SELECT
    COUNT(DISTINCT a.last_name) AS "Unique Last Names"
FROM
    actor a;

--Question 3

SELECT
    a.last_name AS "Actor Last Name",
    COUNT(a.last_name) AS "Number of Times Appeared"
FROM
    actor a
GROUP BY
    "Actor Last Name"
HAVING
    COUNT(a.last_name) = 1
ORDER BY
    "Actor Last Name" ASC;

--Question 4

SELECT
    CONCAT(a.first_name, ' ', a.last_name) AS "Actor",
    COUNT(ma.movie_id) AS "Movie Count"
FROM
    actor a
    JOIN movie_actor ma USING (actor_id)
GROUP BY
    "Actor"
ORDER BY
    "Movie Count" DESC
LIMIT
    1;

--Question 5

SELECT
    i.store_id AS "Store",
    m.title AS "Movie",
    COUNT(i.inventory_id) AS "Inventory Count"
FROM
    movie m
    JOIN inventory i ON m.movie_id = i.movie_id
WHERE
    m.title ILIKE 'Purple Movie'
    AND i.store_id = 1
GROUP BY
    "Movie",
    "Store";

-- Question 6

SELECT
    CONCAT(s.first_name, ' ', s.last_name) AS "Staff Name",
    CONCAT(a.address, ' ', a.address2) AS "Staff Address",
    c.city AS "Staff City",
    LOWER(s.email) AS "Staff Email"
FROM
    staff s 
    JOIN address a ON s.address_id = a.address_id 
    JOIN city c ON a.city_id = c.city_id
ORDER BY
    "Staff Name" ASC;

--Question 7

SELECT 
    m.title AS "Movie",
    CONCAT(a.first_name, ' ', a.last_name) AS "Actor Name"
FROM 
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
    JOIN movie m ON ma.movie_id = m.movie_id
WHERE 
    m.title ILIKE 'Agent Truman'
ORDER BY 
    "Actor Name" ASC;

--Challenge C1

SELECT 
    INITCAP(m.title) AS "Movie",
    STRING_AGG(INITCAP(CONCAT(a.first_name, ' ', a.last_name)), ', ' ORDER BY a.last_name) AS "Actor Name"
FROM 
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
    JOIN movie m ON ma.movie_id = m.movie_id
WHERE 
    m.title ILIKE 'Agent Truman'
GROUP BY
    "Movie";


-- Lab 9

--Question 1

\df

--Question 2

SELECT
    m.movie_id AS "Movie Id"
FROM
    movie m
WHERE
    m.title ILIKE 'Angels Life';

--25

SELECT 
    movie_in_stock(25, 1) AS "Movie in Stock";

--Question 3

CREATE OR REPLACE PROCEDURE sp_add_new_actor(
    new_actor_first_name VARCHAR(30),
    new_actor_last_name VARCHAR(30)
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO actor (first_name, last_name)
    VALUES (new_actor_first_name, new_actor_last_name);

    RAISE NOTICE 'Actor % % has been added to the database',
        new_actor_first_name, new_actor_last_name;
END;
$$;

CALL sp_add_new_actor('Kamil', 'Niznik');

--Question 4

ALTER TABLE country
ADD COLUMN country_code VARCHAR(2);

--Question 5

ALTER TABLE country
ALTER COLUMN country_code TYPE CHAR(2) UNIQUE (country_code),
ADD CONSTRAINT country_code_unque UNIQUE(country_code);

--Question 6

update country
   set country_code = 'UK'
where 
    country = 'United Kingdom';

--Question 7

CREATE TABLE new_staff (
    staff_id SERIAL PRIMARY KEY,
    staff_first_name VARCHAR(30),
    staff_last_name VARCHAR(30),
    staff_email_address VARCHAR(150)
);

INSERT INTO new_staff(staff_id, staff_first_name, staff_last_name, staff_email_address)
SELECT
    staff_id,
    first_name,
    last_name,
    email
FROM
    staff;

--Question 8

SELECT
    m.title AS "Movie Title",
    COUNT(i.inventory_id) AS "Number of Copies"
FROM
    movie m 
    JOIN inventory i ON m.movie_id = i.movie_id
GROUP BY
    "Movie Title"
ORDER BY
    "Number of Copies" DESC,
    "Movie Title" ASC

--Question 9

SELECT
    c.name AS "Category",
    ROUND(AVG(m.length), 2) AS "Average movie length in Minutes"
FROM
    category c 
    JOIN movie_category mc ON c.category_id = mc.category_id
    JOIN movie m ON mc.movie_id = m.movie_id
GROUP BY
    "Category"
ORDER BY
    "Average movie length in Minutes" DESC;

--Question 10

SELECT
    c.name AS "Category",
    ROUND(AVG(m.length), 2) AS "Average Movie Length in Minutes"
FROM 
    movie m
    JOIN movie_category mc USING (movie_id)
    JOIN category c USING (category_id)
GROUP BY
    "Category"
HAVING 
    ROUND(AVG(m.length), 2) > 115.27
ORDER BY 
    "Average Movie Length in Minutes" DESC;

    

