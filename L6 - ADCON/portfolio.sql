-- UP2206709

/*===========================
LAB1 - 03/02/2026
============================*/

--LAB 1 DB
-- Customers Table
CREATE TABLE customers (
    cust_id SERIAL PRIMARY KEY,
    cust_first_name VARCHAR(50) NOT NULL,
    cust_last_name VARCHAR(50) NOT NULL,
    cust_addr_1 VARCHAR(60) NOT NULL,
    cust_addr_2 VARCHAR(60),
    cust_city VARCHAR(30) NOT NULL,
    cust_postcode CHAR(8) NOT NULL,
    cust_phone VARCHAR(15) UNIQUE NOT NULL,
    cust_email VARCHAR(100) UNIQUE NOT NULL
);

-- Products Table
CREATE TABLE products (
    prod_id SERIAL PRIMARY KEY,
    prod_name VARCHAR(50) NOT NULL,
    prod_price DECIMAL(10, 2) NOT NULL CHECK (prod_price > 0)
);

-- Orders Table
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    cust_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (cust_id) REFERENCES customers (cust_id)
);

-- OrderDetails Table
CREATE TABLE order_details (
    order_detail_id SERIAL PRIMARY KEY,
    order_id INT NOT NULL,
    prod_id INT NOT NULL,
    order_qty INT NOT NULL CHECK (order_qty > 0),
    FOREIGN KEY (order_id) REFERENCES orders (order_id),
    FOREIGN KEY (prod_id) REFERENCES products (prod_id)
);

-- Reviews Table
CREATE TABLE reviews (
    review_id SERIAL PRIMARY KEY,
    prod_id INT NOT NULL,
    cust_id INT NOT NULL,
    review_date DATE NOT NULL,
    review_text VARCHAR(500),
    review_rating INT CHECK (review_rating BETWEEN 1 AND 5),
    FOREIGN KEY (prod_id) REFERENCES products (prod_id),
    FOREIGN KEY (cust_id) REFERENCES customers (cust_id)
);

-- Insert Data
-- Customers
INSERT INTO customers (cust_first_name, cust_last_name, cust_addr_1, cust_addr_2, cust_city, cust_postcode, cust_phone, cust_email)
VALUES 
('Alice', 'Smith', '123 Maple Street', NULL, 'Springfield', 'SP1 2AB', '555-123-4567', 'alice.smith@example.com'),
('Bob', 'Jones', '456 Oak Avenue', 'Apt 12', 'Riverdale', 'RV2 3CD', '555-234-5678', 'bob.jones@example.com'),
('Charlie', 'Brown', '789 Birch Lane', NULL, 'Greendale', 'GR3 4EF', '555-345-6789', 'charlie.brown@example.com'),
('Diana', 'Prince', '101 Pine Crescent', 'Unit 5', 'Metropolis', 'MT4 5GH', '555-456-7890', 'diana.prince@example.com'),
('Edward', 'Teach', '202 Cedar Road', NULL, 'Blackbeard Bay', 'BB6 7IJ', '555-567-8901', 'edward.teach@example.com');

-- Products
INSERT INTO products (prod_name, prod_price)
VALUES 
('Laptop', 1200.00),
('Mouse', 25.00),
('Keyboard', 45.00),
('Monitor', 300.00),
('Webcam', 80.00),
('Smartwatch', 250.00);

-- Orders
INSERT INTO orders (cust_id, order_date)
VALUES 
(1, '2025-01-01'),
(2, '2025-01-02'),
(3, '2025-01-03'),
(4, '2025-01-04');

-- OrderDetails
INSERT INTO order_details (order_id, prod_id, order_qty)
VALUES 
(1, 1, 1), -- Laptop for Alice
(1, 2, 2), -- Mouse for Alice
(2, 3, 1), -- Keyboard for Bob
(2, 4, 1), -- Monitor for Bob
(3, 5, 1), -- Webcam for Charlie
(4, 1, 2); -- Laptop for Diana

-- Reviews
INSERT INTO reviews (prod_id, cust_id, review_date, review_text, review_rating)
VALUES 
(1, 1, '2025-01-05', 'Amazing laptop, very fast!', 5),
(2, 1, '2025-01-06', 'Great mouse, fits well in hand.', 4),
(3, 2, '2025-01-07', 'Keyboard is decent for the price.', 3),
(5, 3, '2025-01-08', 'Webcam works well in low light.', 4),
(4, 4, '2025-01-09', 'Monitor resolution is fantastic.', 5);

/*
Question 1:
What are the characteristics of a PRIMARY KEY?

A primary key is unique, cannot be null and a table can only have one primary key.
*/


/*
Question 2:
What is the purpose of FOREIGN KEYs in relational databases?

Foreign keys are used to enforce referential integrity between tables by linking a
column in one table to a primary key in another. They ensure that relationships between
tables remain consistent by preventing invalid records.
*/

/*
Question 3:
Explain the difference between LEFT JOIN and RIGHT JOIN.

A left join returns all records from the left table and the matching records from the right
table, with null values where no match exists. A right join does the opposite,
returning all records from the right table and the matching records from the left table.
*/

/* 
Question 4:
What are the benefits of normalisation in database design?

Normalisation reduces data redundancy and improves data integrity by organising data 
into related tables. It also makes databases easier to maintain and update, while
minimising inconsistencies and updating anomalies.
*/
 

/*
Question 5:
Describe a scenario where you might use a FULL OUTER JOIN.

A full outer join is useful when you want to see all records from both tables,
including rows that do not have matching values in the other table. For example,
comparing two tables to identify matching records as well as records that exist in only one
table, such as finding customers with no orders and orders not linked to any customer).
*/


/*
Question 6:
What is a CROSS JOIN, and in what scenarios might it be used? How does it differ from other types
of joins?

A cross join returns the cartesian product of two tables, meaning every row from one
table is combined with every row from the other. It is used when all possible combinations
are required (such as generating test data or pairing items with every category) and differs
from other joins because it does not use a join condition.
*/

/*
Question 7:
List all customers and their orders, including customers without orders.
*/

SELECT
    CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS "Customer",
    COALESCE(o.order_id, 0) AS "Order"
FROM
    customers c
    LEFT JOIN orders o ON c.cust_id = o.cust_id
GROUP BY
    "Customer",
    "Order"
ORDER BY
    "Customer" ASC;

/*
*/

/*
Question 8:
Find the total amount spent by each customer, including customers who haven't places orders.
Append the '£' sign in front of the amount, and there should be no NULL value but '£ 0.00' - similar
below.
*/

SELECT
    CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS "Customer",
    CONCAT('£', COALESCE(SUM(p.prod_price * od.order_qty), 0)::DECIMAL(10,2)) AS "Total Spending"
FROM
    customers c
    LEFT JOIN orders o ON c.cust_id = o.cust_id
    LEFT JOIN order_details od ON o.order_id = od.order_id
    LEFT JOIN products p ON od.prod_id = p.prod_id
GROUP BY
    "Customer"
ORDER BY
    "Customer" ASC;

/*
Question 9:
List all products along with the total quantity sold for each, including products that were not sold.
*/

SELECT
    P.prod_name AS "Product",
    COALESCE(SUM(od.order_qty), 0) AS "Total Quantity Sold"
FROM
    products p
    LEFT JOIN order_details od ON p.prod_id = od.prod_id
GROUP BY
    "Product"
ORDER BY
    "Product" ASC;

/*
Question 10:
Find the names of customers who have not written a review.
*/

SELECT
    CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS "Customer"
FROM
    customers c
    LEFT JOIN reviews r ON c.cust_id = r.cust_id
WHERE
    r.review_id IS NULL
ORDER BY
    "Customer" ASC;

/*
Question 11:
List all orders numbers placed after January 1, 2025, along with the customers who placed them.
*/

SELECT
    o.order_id AS "Order Number",
    CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS "Customer"
FROM 
    orders o
    JOIN customers c ON o.cust_id = c.cust_id
WHERE
    o.order_date > DATE '2025-01-01'
ORDER BY
    "Order Number";

/*
Question 12:
Find all products reviewed by customers who have placed an order for a "Laptop." Include the
Customer ID in the result to verify which customers reviewed these products.
*/

SELECT DISTINCT
    r.cust_id AS "Customer ID",
    p.prod_name AS "Reviewed Product"
FROM
    orders o
    JOIN order_details od ON o.order_id = od.order_id
    JOIN products p_laptop ON od.prod_id = p_laptop.prod_id
    JOIN reviews r ON o.cust_id = r.cust_id
    JOIN products p ON r.prod_id = p.prod_id
WHERE
    p_laptop.prod_name = 'Laptop'
ORDER BY
    "Customer ID",
    "Reviewed Product";

/*
Question 13:
Find the average review rating for each product, including products that have no reviews. Round
result to 1 decimal place and if the product has no reviews then it should return 'N/A' rating.
*/

SELECT
    p.prod_name AS "Product",
    CASE
        WHEN COUNT(r.review_rating) = 0 THEN 'N/A'
        ELSE ROUND(AVG(r.review_rating)::NUMERIC, 1)::TEXT
    END AS "Average Rating"
FROM
    products p
    LEFT JOIN reviews r ON p.prod_id = r.prod_id
GROUP BY
    "Product"
ORDER BY
    "Product" ASC;

/*
Question 14:
Find customers ID and full name who have written a review for a product they did not purchase and
what was the product name.
*/

SELECT DISTINCT
    c.cust_id AS "Customer ID",
    CONCAT(c.cust_first_name, ' ', c.cust_last_name) AS "Customer",
    p.prod_name AS "Product Reviewed (Not Purchased)"
FROM
    reviews r
    JOIN customers c ON c.cust_id = r.cust_id
    JOIN products p ON p.prod_id = r.prod_id
WHERE NOT EXISTS (
    SELECT 
        1
    FROM
        orders o
        JOIN order_details od ON od.order_id = o.order_id
    WHERE
        o.cust_id = r.cust_id
        AND od.prod_id = r.prod_id
    )   
ORDER BY
    "Customer ID",
    "Product Reviewed (Not Purchased)";

/*
Question 15:
Design a simple ERD (just PKs, FKs, CKs and data type for each) for a university system where:
- The university has many departments, and each department offers multiple courses.
- Each course consists of multiple modules.
- A student can enrol in only one course, but will take multiple modules.
- A lecturer can teach multiple modules, and these modules can belong to different courses.
*/

--On Worksheet

/*===========================
LAB2 - 10/02/2026
============================*/

--Lab 2.1
--\c adcon_lab2_consumer_complaints;

CREATE TABLE consumer_complaints (
    date_received DATE,
    product_name VARCHAR(100),
    sub_product VARCHAR(100),
    issue VARCHAR(255),
    sub_issue VARCHAR(255),
    consumer_complaint_narrative TEXT,
    company_public_response TEXT,
    company VARCHAR(150),
    state_name CHAR(2),
    zip_code VARCHAR(10),
    tags VARCHAR(100),
    consumer_consent_provided VARCHAR(50),
    submitted_via VARCHAR(50),
    date_sent DATE,
    company_response_to_consumer VARCHAR(150),
    timely_response VARCHAR(5),
    consumer_disputed VARCHAR(5),
    complaint_id INTEGER PRIMARY KEY
);

-- Q1. How many complaints were received and sent on the same day
SELECT
    COUNT(*) AS "Same Day Complaints",
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM consumer_complaints), 2) AS "Percentage of Total (%)"
FROM
    consumer_complaints cc
WHERE
    cc.date_received = cc.date_sent;


-- Q2. Complaints received in the state of New York
SELECT
    cc.complaint_id AS "Complaint ID",
    TO_CHAR(cc.date_received, 'DD Mon YYYY') AS "Date Received",
    cc.product_name AS "Product",
    cc.issue AS "Issue",
    cc.company AS "Company",
    cc.zip_code AS "ZIP Code",
    cc.company_response_to_consumer AS "Company Response"
FROM
    consumer_complaints cc
WHERE
    cc.state_name = 'NY'
ORDER BY
    cc.date_received ASC,
    cc.product_name ASC
LIMIT 25;

-- Q3. Complaints received in New York and California
SELECT
    cc.complaint_id AS "Complaint ID",
    TO_CHAR(cc.date_received, 'DD Mon YYYY') AS "Date Received",
    CASE
        WHEN cc.state_name = 'NY' THEN 'New York'
        WHEN cc.state_name = 'CA' THEN 'California'
    END AS "State",
    cc.product_name AS "Product",
    cc.issue AS "Issue",
    cc.company AS "Company",
    cc.company_response_to_consumer AS "Company Response"
FROM
    consumer_complaints cc
WHERE
    cc.state_name IN ('NY', 'CA')
ORDER BY
    cc.state_name ASC,
    cc.date_received ASC
LIMIT 25;

-- Q4. All rows with 'Credit' in the Product field
SELECT
    cc.complaint_id AS "Complaint ID",
    TO_CHAR(cc.date_received, 'DD Mon YYYY') AS "Date Received",
    cc.product_name AS "Product",
    cc.sub_product AS "Sub Product",
    cc.issue AS "Issue",
    cc.company AS "Company",
    cc.state_name AS "State",
    cc.company_response_to_consumer AS "Company Response"
FROM
    consumer_complaints cc
WHERE
    cc.product_name ILIKE '%Credit%'
ORDER BY
    cc.product_name ASC,
    cc.date_received ASC
LIMIT 25;

-- Q5. All rows with 'Late' in the Issue field
SELECT
    cc.complaint_id AS "Complaint ID",
    TO_CHAR(cc.date_received, 'DD Mon YYYY') AS "Date Received",
    cc.product_name AS "Product",
    cc.issue AS "Issue",
    cc.sub_issue AS "Sub Issue",
    cc.company AS "Company",
    cc.state_name AS "State",
    cc.timely_response AS "Timely Response"
FROM
    consumer_complaints cc
WHERE
    cc.issue ILIKE '%Late%'
ORDER BY
    cc.date_received ASC,
    cc.issue ASC
LIMIT 25;

--Lab 2.2
--\c adcon_lab2_2;

CREATE TABLE console_games (
    game_rank INTEGER,
    game_name VARCHAR(200),
    platform VARCHAR(10),
    game_year INTEGER,
    genre VARCHAR(20),
    publisher VARCHAR(100),
    na_sales FLOAT8,
    eu_sales FLOAT8,
    jp_sales FLOAT8,
    other_sales FLOAT8
);

CREATE TABLE console_dates (
    platform VARCHAR(10) PRIMARY KEY,
    first_retail_availability DATE,
    discontinued DATE,
    units_sold_millions FLOAT8,
    comment VARCHAR(255)
);

SET datestyle = 'ISO, DMY';

COPY console_games (game_rank, game_name, platform, game_year, genre, publisher, na_sales, eu_sales, jp_sales, other_sales)
FROM '/home/up2206709/ConsoleGames.csv'
DELIMITER ','
CSV HEADER;

COPY console_dates (platform, first_retail_availability, discontinued, units_sold_millions, comment)
FROM '/home/up2206709/ConsoleDates.csv'
DELIMITER ','
CSV HEADER;

SET datestyle = 'ISO, MDY';

-- Q6. Percentage of Global Sales made in North America
SELECT
    ROUND(SUM(cg.na_sales)::NUMERIC * 100.0 / SUM(cg.na_sales + cg.eu_sales + cg.jp_sales + cg.other_sales)::NUMERIC, 2) AS "NA Sales (%)",
    ROUND(SUM(cg.na_sales)::NUMERIC, 2) AS "NA Sales (Millions)",
    ROUND(SUM(cg.na_sales + cg.eu_sales + cg.jp_sales + cg.other_sales)::NUMERIC, 2) AS "Global Sales (Millions)"
FROM
    console_games cg;

-- Q7. CREATE VIEW of game titles ordered by platform ASC, year of release DESC
CREATE VIEW vw_games_by_platform AS
SELECT
    cg.game_name AS "Game Title",
    cg.platform AS "Platform",
    cg.game_year AS "Year of Release",
    cg.genre AS "Genre",
    cg.publisher AS "Publisher"
FROM
    console_games cg
ORDER BY
    cg.platform ASC,
    cg.game_year DESC;

SELECT * FROM vw_games_by_platform;

-- Q8. For each game title, extract only the first four letters of the publisher's name
SELECT
    cg.game_name AS "Game Title",
    LEFT(cg.publisher, 4) AS "Publisher"
FROM
    console_games cg
WHERE
    cg.publisher IS NOT NULL
ORDER BY
    cg.publisher ASC,
    cg.game_name ASC;

-- Q9. Display all console platforms which were released either 
-- just before Black Friday (Nov) or just before Christmas (Dec) in any year.

SELECT
    cd.platform AS "Platform",
    TO_CHAR(cd.first_retail_availability, 'DD Mon YYYY') AS "Release Date",
    CASE
        WHEN EXTRACT(MONTH FROM cd.first_retail_availability) = 11
            THEN 'Released before Black Friday'
        WHEN EXTRACT(MONTH FROM cd.first_retail_availability) = 12
            THEN 'Released before Christmas'
    END AS "Release Period"
FROM
    console_dates cd
WHERE
    EXTRACT(MONTH FROM cd.first_retail_availability) IN (11, 12)
ORDER BY
    cd.first_retail_availability ASC;

-- Q10. Order the platforms by their longevity in ascending order
-- i.e., the platform which was available for the longest at the bottom.
-- Hint: Calculate the longevity in number of days.

SELECT
    cd.platform AS "Platform",
    cd.first_retail_availability AS "Release Date",
    cd.discontinued AS "Discontinued Date",
    (cd.discontinued - cd.first_retail_availability) AS "Longevity (Days)"
FROM
    console_dates cd
WHERE
    cd.discontinued IS NOT NULL
ORDER BY
    "Longevity (Days)" ASC;

-- Q10. Order the platforms by their longevity in ascending order
-- i.e., the platform which was available for the longest at the bottom.
-- Hint: Calculate the longevity in number of days.

SELECT
    cd.platform AS "Platform",
    cd.first_retail_availability AS "Release Date",
    cd.discontinued AS "Discontinued Date",
    (cd.discontinued - cd.first_retail_availability) AS "Longevity (Days)"
FROM
    console_dates cd
WHERE
    cd.discontinued IS NOT NULL
ORDER BY
    "Longevity (Days)" ASC;

-- Q11. Demonstrate how to deal with the game_year column
-- if the client wants to convert it to a different data type.

ALTER TABLE console_games
ALTER COLUMN game_year TYPE VARCHAR(4);

/*===========================
LAB3 - 17/02/2026
============================*/

-- LAB 3 

-- OWNERS TABLE

CREATE TABLE owners (
    owner_id INT PRIMARY KEY,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    street_address VARCHAR(100),
    city VARCHAR(50),
    state_code VARCHAR(10),
    state_full VARCHAR(50),
    zip_code INT
);

-- PETS TABLE

CREATE TABLE pets (
    pet_id VARCHAR(10) PRIMARY KEY,
    pet_name VARCHAR(50),
    pet_type VARCHAR(30),
    gender VARCHAR(10),
    age INT,
    owner_id INT,
    CONSTRAINT fk_pets_owner
        FOREIGN KEY (owner_id)
        REFERENCES owners(owner_id)
);

-- PROCEDURES DETAILS TABLE

CREATE TABLE procedures_details (
    procedure_type VARCHAR(50),
    procedure_sub_code INT,
    procedure_description VARCHAR(100),
    procedure_price NUMERIC(10,2),

    CONSTRAINT pk_procedure_details
        PRIMARY KEY (
            procedure_type,
            procedure_sub_code
        )
);

-- PROCEDURES HISTORY TABLE

CREATE TABLE procedures_history (
    pet_id VARCHAR(10),
    procedure_date DATE,
    procedure_type VARCHAR(50),
    procedure_sub_code INT,

    CONSTRAINT fk_history_pet
        FOREIGN KEY (pet_id)
        REFERENCES pets(pet_id),

    CONSTRAINT fk_history_procedure
        FOREIGN KEY (
            procedure_type,
            procedure_sub_code
        )
        REFERENCES procedures_details (
            procedure_type,
            procedure_sub_code
        )
);


-- IMPORT OWNERS CSV

COPY owners (
    owner_id,
    first_name,
    last_name,
    street_address,
    city,
    state_code,
    state_full,
    zip_code
)
FROM '/home/up2206709/Owners.csv'
DELIMITER ','
CSV HEADER;


-- IMPORT PETS CSV

COPY pets (
    pet_id,
    pet_name,
    pet_type,
    gender,
    age,
    owner_id
)
FROM '/home/up2206709/Pets.csv'
DELIMITER ','
CSV HEADER;


-- IMPORT PROCEDURES DETAILS CSV

COPY procedures_details (
    procedure_type,
    procedure_sub_code,
    procedure_description,
    procedure_price
)
FROM '/home/up2206709/ProceduresDetails.csv'
DELIMITER ','
CSV HEADER;


-- IMPORT PROCEDURES HISTORY CSV

SET datestyle = 'ISO, DMY';

COPY procedures_history (
    pet_id,
    procedure_date,
    procedure_type,
    procedure_sub_code
)
FROM '/home/up2206709/ProceduresHistory.csv'
DELIMITER ','
CSV HEADER;

SELECT COUNT(*) FROM owners;
SELECT COUNT(*) FROM pets;
SELECT COUNT(*) FROM procedures_details;
SELECT COUNT(*) FROM procedures_history;

--Q1. Extract information on pet’s names and owner names side-by-side

SELECT
    p.pet_name AS "Pet Name",
    INITCAP(o.first_name || ' ' || o.last_name) AS "Owner Name"
FROM
    pets p
    JOIN owners o ON p.owner_id = o.owner_id
ORDER BY
    p.pet_name;

--Q2. Find out which pets from this clinic had procedures performed

SELECT DISTINCT
    p.pet_name AS "Pet Name"
FROM
    pets p
    JOIN procedures_history ph ON p.pet_id = ph.pet_id
ORDER BY
    p.pet_name;

--Q3. Match up all procedures performed to their descriptions

SELECT
    ph.pet_id AS "Pet ID",
    pd.procedure_type AS "Procedure Type",
    pd.procedure_sub_code AS "Procedure Sub Code",
    pd.procedure_description AS "Procedure Description",
    ph.procedure_date AS "Procedure Date"
FROM
    procedures_history ph
    JOIN procedures_details pd
        ON ph.procedure_type = pd.procedure_type
        AND ph.procedure_sub_code = pd.procedure_sub_code
ORDER BY
    ph.procedure_date;

--Q4. Extract a table of individual costs (procedure prices) incurred by owners 
--of pets from the clinic in question.
--This table should have owner and procedure price side-by-side.

SELECT
    INITCAP(o.first_name || ' ' || o.last_name) AS "Owner Name",
    p.pet_name AS "Pet Name",
    pd.procedure_description AS "Procedure",
    '£' || TO_CHAR(pd.procedure_price, 'FM999990.00') AS "Procedure Price"
FROM
    owners o
    JOIN pets p
        ON o.owner_id = p.owner_id
    JOIN procedures_history ph
        ON p.pet_id = ph.pet_id
    JOIN procedures_details pd
        ON ph.procedure_type = pd.procedure_type
        AND ph.procedure_sub_code = pd.procedure_sub_code
ORDER BY
    o.last_name,
    o.first_name,
    p.pet_name;

--Q7. Flow of operations within the combined query

-- Search available movies by date and location
-- Retrieve available seats for the selected screening
-- Select one available seat
-- Insert a new booking into the Bookings table
-- Return the generated booking_id
-- Update the Payments table
-- Set payment status to completed
-- Store the payment date and time

/*===========================
LAB4 - 24/02/2026
============================*/

-- Lab 4


-- Q1. You are given the following ERD (or Fig 1).
-- Write 4 separate queries that will contain a
-- SELECT, INSERT, UPDATE and DELETE.


-- SELECT

SELECT
    INITCAP(a.first_name || ' ' || a.last_name) AS "Actor Name",
    INITCAP(m.title) AS "Movie Title"
FROM
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
    JOIN movie m ON ma.movie_id = m.movie_id
WHERE
    a.last_name = 'CHASE';


-- INSERT

INSERT INTO actor (
    first_name,
    last_name
)
VALUES (
    'KAMIL',
    'NIZNIK'
);


-- UPDATE

UPDATE movie
SET
    rental_rate = 4.99
WHERE
    movie_id = 10;


-- DELETE

DELETE FROM movie_actor
WHERE
    actor_id = 5
    AND movie_id = 12;


-- Q2. CHECK WORKSHEET


-- Q3. List the first 10 last names of actors,
-- and how many times the similar last names are repeating.

SELECT
    last_name AS "Last Name",
    COUNT(*) AS "Count"
FROM
    actor
GROUP BY
    last_name
ORDER BY
    last_name
LIMIT
    10;


-- Q4. First 10 movies with actor count (Title Case).

SELECT
    INITCAP(m.title) AS "Film Title",
    COUNT(ma.actor_id) AS "Number of Actors"
FROM
    movie m
    JOIN movie_actor ma ON m.movie_id = ma.movie_id
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    m.title
LIMIT
    10;


-- Q5. Using the January 2022 payment table and customer,
-- list the total paid by each customer.

SELECT
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer",
    '£' || TO_CHAR(SUM(p.amount), 'FM999990.00') AS "Total Paid"
FROM
    customer c
    JOIN payment_p2022_01 p ON c.customer_id = p.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY
    c.last_name,
    c.first_name
LIMIT
    10;


-- Q6. Use subqueries to display all actors
-- who appear in the movie Cowboy Doom.

SELECT
    INITCAP(first_name || ' ' || last_name) AS "Actor Name"
FROM
    actor
WHERE
    actor_id IN (
        SELECT
            actor_id
        FROM
            movie_actor
        WHERE
            movie_id = (
                SELECT
                    movie_id
                FROM
                    movie
                WHERE
                    title = 'COWBOY DOOM'
            )
    )
ORDER BY
    last_name,
    first_name;


-- Q7. Use subqueries to select name, last name,
-- email address of all customers from the UK.

SELECT
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer Name",
    LOWER(c.email) AS "Email"
FROM
    customer c
WHERE
    c.address_id IN (
        SELECT
            a.address_id
        FROM
            address a
        WHERE
            a.city_id IN (
                SELECT
                    ci.city_id
                FROM
                    city ci
                WHERE
                    ci.country_id = (
                        SELECT
                            co.country_id
                        FROM
                            country co
                        WHERE
                            co.country = 'United Kingdom'
                    )
            )
    )
ORDER BY
    c.last_name,
    c.first_name;


-- Q8. List all the movies from Sci-Fi category
-- released after 1999.

SELECT
    m.movie_id AS "Movie ID",
    INITCAP(m.title) AS "Title",
    m.release_year AS "Release Year"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
WHERE
    c.name = 'Sci-Fi'
    AND m.release_year > 1999
ORDER BY
    m.release_year DESC,
    m.title;


-- Q9. Select top 10 most frequently rented movies
-- in descending order.

SELECT
    INITCAP(m.title) AS "Film Title",
    COUNT(r.rental_id) AS "Times Rented"
FROM
    movie m
    JOIN inventory i ON m.movie_id = i.movie_id
    JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    "Times Rented" DESC,
    m.title
LIMIT
    10;


-- Q10. How much money made each store in April 2022?

SELECT
    s.store_id AS "Store ID",
    '£' || TO_CHAR(SUM(p.amount), 'FM999990.00') AS "Revenue (Apr 2022)"
FROM
    store s
    JOIN staff st ON s.store_id = st.store_id
    JOIN payment_p2022_04 p ON st.staff_id = p.staff_id
GROUP BY
    s.store_id
ORDER BY
    s.store_id;

/*===========================
LAB5 - 03/03/2026
============================*/

-- Lab 5

--Q1. You are given the following query:

SELECT first_name, last_name, hire_date
FROM Employees
WHERE
    Title = 'Sales Representative';


--Relational Algebra (RA)

π first_name, last_name, hire_date
(
    σ Title = 'Sales Representative'
    (Employees)
)


--Tree Diagram

π first_name, last_name, hire_date
    |
σ Title = 'Sales Representative'
    |
Employees


--Q2. Let’s expand the above query and we are adding a second WHERE clause filter.
--Write the new RA and the tree diagram.

SELECT first_name, last_name, hire_date
FROM Employees
WHERE
    Title = 'Sales Representative'
    AND Country = 'UK';

--Relational Algebra (RA)

π first_name, last_name, hire_date
(
    σ Title = 'Sales Representative' AND Country = 'UK'
    (Employees)
)

--Tree Diagram

π first_name, last_name, hire_date
    |
σ Title = 'Sales Representative' AND Country = 'UK'
    |
Employees

--Q3. The following query has a conditional WHERE clause and ordering.
--What would be the RA and query tree for this?

SELECT order_id, order_date, shipper
FROM orders
INNER JOIN shippers
    ON shippers.shipper_id = orders.ship_via
WHERE
    order_id < 10300
ORDER BY
    order_id;


--Relational Algebra (RA)

τ order_id
(
    π order_id, order_date, shipper
    (
        σ order_id < 10300
        (
            orders ⨝ orders.ship_via = shippers.shipper_id shippers
        )
    )
)


--Tree Diagram

τ order_id
    |
π order_id, order_date, shipper
    |
σ order_id < 10300
    |
orders ⨝ orders.ship_via = shippers.shipper_id shippers

--Q4. Assuming that we have two relations R1 and R2 where R1 has 10 tuples (records)
--and R2 has 5, how many records will be there in the result
--of the operation R1 x R2 (cartesian product)?

--Answer:
--d. 50 Records
--A Cartesian Product multiplies every tuple in R1
--with every tuple in R2.


--Q5. Consider a database with the following schema:
--USER      (name, age, gender) PK - name
--FREQUENTS (name, pizzeria) PK - name, pizzeria
--EATS      (name, pizza) PK - name, pizza
--SERVES    (pizzeria, pizza, price) PK - pizzeria, pizza
--Find the names of all females who eat either mushroom or pepperoni pizza (or both).


--SQL Query

SELECT DISTINCT
    u.name
FROM
    "USER" u
    JOIN EATS e ON u.name = e.name
WHERE
    u.gender = 'Female'
    AND e.pizza IN ('mushroom', 'pepperoni')
ORDER BY
    u.name;


--Relational Algebra (RA)

π name
(
    σ gender = 'Female' AND (pizza = 'mushroom' OR pizza = 'pepperoni')
    (
        USER ⨝ USER.name = EATS.name EATS
    )
)


--Query Tree

π name
    |
σ gender = 'Female' AND (pizza = 'mushroom' OR pizza = 'pepperoni')
    |
USER ⨝ USER.name = EATS.name EATS



-- Q6. Using movie_rental database, calculate what is the average movie length of all movies in minutes.

SELECT
    ROUND(AVG(length), 2) AS "Average Movie Length (Minutes)"
FROM
    movie;


-- Q7. Now that you have the average of all movies,
-- what is the average movie length per category?
-- Round it to the nearest two decimal places in descending order.

SELECT
    c.name AS "Category",
    ROUND(AVG(m.length), 2) AS "Average Length (Minutes)"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
GROUP BY
    c.category_id,
    c.name
ORDER BY
    ROUND(AVG(m.length), 2) DESC;


-- Q8. Which of the movie categories are above average?
-- Do not use LIMIT but select only categories that are above the average
-- in descending order and rounded to nearest two decimal places.

SELECT
    c.name AS "Category",
    ROUND(AVG(m.length), 2) AS "Average Length (Minutes)"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
GROUP BY
    c.category_id,
    c.name
HAVING
    AVG(m.length) > (
        SELECT
            AVG(length)
        FROM
            movie
    )
ORDER BY
    AVG(m.length) DESC;


-- Q9. Which actor appeared in the most movies?
-- List the actor ID, first and last name
-- along with the total number of movies.

SELECT
    a.actor_id AS "Actor ID",
    INITCAP(a.first_name) AS "First Name",
    INITCAP(a.last_name) AS "Last Name",
    COUNT(ma.movie_id) AS "Total Movies"
FROM
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
GROUP BY
    a.actor_id,
    a.first_name,
    a.last_name
ORDER BY
    COUNT(ma.movie_id) DESC
LIMIT
    1;


-- Q10. List the last names that are unique for all actors
-- in alphabetical order.
-- The last name is not repeated more than once in the database.

SELECT
    INITCAP(last_name) AS "Unique Last Name"
FROM
    actor
GROUP BY
    last_name
HAVING
    COUNT(last_name) = 1
ORDER BY
    last_name;

/*===========================
LAB6 - 10/03/2026
============================*/

-- Lab 6


-- Q1. Connect to the movie_rental database (that you have installed in LAB3)
-- and change the phone number from the current one to 02392844444
-- for address with id 100. Do not alter any other data/attribute.

UPDATE address
SET
    phone = '02392844444'
WHERE
    address_id = 100;


-- Q2. Create a query that will return all the details for the record
-- where the phone number is 02392844444 and use EXPLAIN.
-- Take a screenshot of the output.

EXPLAIN
SELECT
    *
FROM
    address
WHERE
    phone = '02392844444';


-- a. Apply an INDEX on the phone attribute

CREATE INDEX idx_address_phone
ON address(phone);


-- b. Use EXPLAIN again. What are the differences?
-- Which one performs better and why?

EXPLAIN
SELECT
    *
FROM
    address
WHERE
    phone = '02392844444';


-- c. Delete the INDEX you have created in Q3.

DROP INDEX idx_address_phone;


-- Q3. Create a VIEW (customer_details) that will hold the customers details exactly as below.

CREATE VIEW customer_details AS
SELECT
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer",
    c.email || ' | ' || a.phone AS "Contact Details",
    a.address AS "Customer Address",
    ci.city AS "Customer City",
    co.country AS "Customer Country"
FROM
    customer c
    JOIN address a ON c.address_id = a.address_id
    JOIN city ci ON a.city_id = ci.city_id
    JOIN country co ON ci.country_id = co.country_id
ORDER BY
    co.country,
    ci.city,
    c.last_name,
    c.first_name;

SELECT
    *
FROM
    customer_details;


-- Q4. Create a new VIEW (active_customer_vw) that will show ALL active customers
-- and the email address is partially obscured (first 6 characters).
-- Pay attention to column names, capitalisation and concatenation.

CREATE VIEW active_customer_vw AS
SELECT
    c.customer_id AS "Customer ID",
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer Name",
    '****' || SUBSTRING(LOWER(c.email) FROM 7) AS "Customer Email"
FROM
    customer c
WHERE
    c.active = 1
ORDER BY
    c.customer_id;

SELECT
    *
FROM
    active_customer_vw;


-- Q5. We know that actors Cate McQueen and Cuba Birch
-- have a total of 54 movies.
-- List the name of all the movies they have played together.

SELECT
    INITCAP(m.title) AS "Movie Title"
FROM
    movie m
    JOIN movie_actor ma1 ON m.movie_id = ma1.movie_id
    JOIN actor a1 ON ma1.actor_id = a1.actor_id
    JOIN movie_actor ma2 ON m.movie_id = ma2.movie_id
    JOIN actor a2 ON ma2.actor_id = a2.actor_id
WHERE
    a1.first_name = 'CATE'
    AND a1.last_name = 'MCQUEEN'
    AND a2.first_name = 'CUBA'
    AND a2.last_name = 'BIRCH'
ORDER BY
    m.title;


-- Q6. List the first name and last name of all active customers
-- along with the number of rentals (how many movies they rented).
-- List them from higher number of rentals to lowest.

SELECT
    INITCAP(c.first_name) AS "First Name",
    INITCAP(c.last_name) AS "Last Name",
    COUNT(r.rental_id) AS "Number of Rentals"
FROM
    customer c
    JOIN rental r ON c.customer_id = r.customer_id
WHERE
    c.active = 1
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name
ORDER BY
    COUNT(r.rental_id) DESC,
    c.last_name,
    c.first_name;


-- Challenge


-- C1. Using subqueries, list the concatenated first name and last name
-- along with the email address as a separate column
-- of all customers that have rented an action movie.
-- List them in alphabetical order first name then last name.

SELECT DISTINCT
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer Name",
    LOWER(c.email) AS "Email"
FROM
    customer c
WHERE
    c.customer_id IN (
        SELECT
            r.customer_id
        FROM
            rental r
        WHERE
            r.inventory_id IN (
                SELECT
                    i.inventory_id
                FROM
                    inventory i
                WHERE
                    i.movie_id IN (
                        SELECT
                            mc.movie_id
                        FROM
                            movie_category mc
                        WHERE
                            mc.category_id IN (
                                SELECT
                                    cat.category_id
                                FROM
                                    category cat
                                WHERE
                                    cat.name = 'Action'
                            )
                    )
            )
    )
ORDER BY
    "Customer Name";


-- C2. Select all actors that have the first name
-- or last name starting with letter S,
-- that appear in G, PG or NC-17 rated movies.

SELECT
    INITCAP(a.first_name || ' ' || a.last_name) AS "Actor Name",

    CASE
        WHEN EXISTS (
            SELECT
                1
            FROM
                movie_actor ma
                JOIN movie m ON ma.movie_id = m.movie_id
            WHERE
                ma.actor_id = a.actor_id
                AND m.rating = 'G'
        )
        THEN 'Y'
        ELSE 'N'
    END AS "G Rated Movie",

    CASE
        WHEN EXISTS (
            SELECT
                1
            FROM
                movie_actor ma
                JOIN movie m ON ma.movie_id = m.movie_id
            WHERE
                ma.actor_id = a.actor_id
                AND m.rating = 'PG'
        )
        THEN 'Y'
        ELSE 'N'
    END AS "PG Rated Movie",

    CASE
        WHEN EXISTS (
            SELECT
                1
            FROM
                movie_actor ma
                JOIN movie m ON ma.movie_id = m.movie_id
            WHERE
                ma.actor_id = a.actor_id
                AND m.rating = 'NC-17'
        )
        THEN 'Y'
        ELSE 'N'
    END AS "NC-17 Rated Movie"

FROM
    actor a
WHERE
    a.first_name LIKE 'S%'
    OR a.last_name LIKE 'S%'
ORDER BY
    a.first_name,
    a.last_name;

/*===========================
LAB7 - 17/03/2026
============================*/

--Lab 7

--Q1. Create read-only access to the "staff" table to a new role called "junior_analyst". In order to achieve this you will need to 
--follow a couple of steps. The steps order is given but you will need to write the code (syntaxes). Use 2 
--terminals - one for super admin (your UP number, connected to the movie_rental database) and one for the created role.  

--a. Create the Role junior_analyst with a Password and login rights

CREATE ROLE junior_analyst WITH LOGIN PASSWORD 'testPassword2026!';

--b. Login with junior_analyst role (using 2nd terminal)

psql -h localhost -p 5432 -U junior_analyst -d adcon_movie_rental

--c. Try to select the staff table

SELECT
    *
FROM
    staff;

--d. Grant SELECT on the table STAFF to the role junior_analyst:

GRANT SELECT
ON TABLE staff
TO junior_analyst;

--e. Select staff table again. You should be able to see staff table data.
SELECT
    *
FROM
    staff;

--Q2. Following a similar process as above, how would you grant INSERT access to the "payment_p2022_01" table to a new 
-- role called "cashier"? 

--a. Create the role with correct logins and access level

CREATE ROLE cashier_adcon WITH LOGIN PASSWORD 'testPassword2026!';

--b. Grant the insert permission for cashier role for the table payment_p2022_01

GRANT USAGE, SELECT
ON SEQUENCE payment_p2022_01_payment_id_seq
TO cashier_adcon;

--c. Login with cashier role (using 2nd terminal)

psql -h localhost -p 5432 -U cashier_adcon -d adcon_movie_rental

--d. Try to make the following INSERT. Depending on how you granted the permissions, you might
-- have an error. Fix the error on grant. If no error is generated and the INSERT was made, move to question 3.

INSERT INTO payment_p2022_01(customer_id, staff_id, rental_id, amount, payment_date) 
VALUES (1, 1, 1, 5.99, CURRENT_TIMESTAMP);

--Q3. Using your cashier role, try to SELECT * FROM rental;. You should not be able to do so.

SELECT
    *
FROM
    rental;

--a. Switch to your superuser role and allow the role cashier to make SELECT and  INSERT from rental table.
--CODE:

GRANT SELECT, INSERT
ON TABLE rental
TO cashier_adcon;

--b. Using the 2nd terminal (with cashier role) make the following INSERT:

INSERT INTO rental (rental_id, rental_date, inventory_id, customer_id, return_date, staff_id, last_update)
VALUES (17000, CURRENT_DATE, 1, 1, NULL, 1, CURRENT_TIMESTAMP);

--- see if the insert was made (you should have the today date)
--SELECT * FROM rental WHERE rental_id = 17000;

SELECT
    *
FROM
    rental
WHERE
    rental_id = 17000;

--c. Using the role of cashier, DELETE the record with ID 17000 
--DELETE FROM rental WHERE rental_id = 17000;

DELETE FROM rental
WHERE
    rental_id = 17000;

--d. It should fail. How you can fix this and delete the record using cashier role?

GRANT DELETE
ON TABLE rental
TO cashier_adcon;

-- Then run the DELETE again using the cashier role

DELETE FROM rental
WHERE
    rental_id = 17000;

--Q4. How would you give a role named "manager" the ability to update the "country" table and also give them permission to grant this privilege to  another role called “sales”?

--a. Create the role manager with all necessary permissions (login, update and to grant permissions to others)
--CODE:

CREATE ROLE manager_adcon
WITH
    LOGIN
    PASSWORD 'testPassword2026!';

GRANT UPDATE
ON TABLE country
TO manager_adcon
WITH GRANT OPTION;


--b. Create a role sales but only login permissions
--CODE:

CREATE ROLE sales_adcon
WITH
    LOGIN
    PASSWORD 'testPassword2026!';


--c. Login as manager and grant the UPDATE on COUNTRY  permission for sales role 
--CODE:

psql -h localhost -p 5432 -U manager_adcon -d adcon_movie_rental


GRANT UPDATE
ON TABLE country
TO sales_adcon;


--d. Login as sales make the following update
--UPDATE country SET last_update = NOW() WHERE country_id = 102;

psql -h localhost -p 5432 -U sales_adcon -d adcon_movie_rental


UPDATE country
SET 
    last_update = NOW()
WHERE
    country_id = 102;


-- Most likely you will have an error - Why? Think to the Transaction Analysis. Adjust the privileges for ‘manager’ and  ‘sales’  and perform the UPDATE from ‘sales’ account.

-- The UPDATE needs SELECT permission as well because PostgreSQL must read the row
-- using the WHERE condition before it can update it.

-- Run this as superuser:

GRANT SELECT
ON TABLE country
TO manager_adcon
WITH GRANT OPTION;


-- Run this as manager_adcon:

GRANT SELECT
ON TABLE country
TO sales_adcon;


-- Then run this again as sales_adcon:

UPDATE country
SET 
    last_update = NOW()
WHERE
    country_id = 102;


--e. Check if the update was successful as sales - for last_update you should have the current data and time.
--SELECT * FROM country WHERE country_id=102;

SELECT
    *
FROM
    country
WHERE
    country_id = 102;



--Q5. Using the superuser role, create the following VIEW:
--CREATE VIEW customer_view AS SELECT * FROM customer;

CREATE VIEW customer_view AS
SELECT
    *
FROM
    customer;


--a. How you will allow the "sales" role the ability to access the view without granting them direct access to the table?
--CODE:

GRANT SELECT
ON TABLE customer_view
TO sales_adcon;


--b. SELECT * FROM customer; should fail with “ERROR:  permission denied for table customer”

SELECT
    *
FROM
    customer;


--SELECT * FROM customer_view; Should work without any issue

SELECT
    *
FROM
    customer_view;

--Q6. As superuser add a new staff member 
--INSERT INTO staff (staff_id, first_name, last_name, address_id, email, store_id,      active, username, password, last_update, picture)
--VALUES (3, 'Val','Adam', 5,'val.adam@sakilastaff.com', 1,'t', 'valadam',     '8cb2237d0679ca88db6464eac60da96345513964', CURRENT_TIMESTAMP, NULL);

INSERT INTO staff (
    staff_id,
    first_name,
    last_name,
    address_id,
    email,
    store_id,
    active,
    username,
    password,
    last_update,
    picture
)
VALUES (
    3,
    'Val',
    'Adam',
    5,
    'val.adam@sakilastaff.com',
    1,
    't',
    'valadam',
    '8cb2237d0679ca88db6464eac60da96345513964',
    CURRENT_TIMESTAMP,
    NULL
);


--a. Create a new role as “admin” that will have the capability to create new roles.

CREATE ROLE admin_adcon
WITH
    LOGIN
    CREATEROLE
    PASSWORD 'testPassword2026!';


--b. Assign the staff named “Val” to admin group.

CREATE ROLE val_adcon
WITH
    LOGIN
    PASSWORD 'testPassword2026!';

GRANT admin_adcon
TO val_adcon;


--c. If everything was executed correctly, running the \du command you should have the following entry

\du

--Q7. How would you create a role "senior_analyst" that is able to create new tables, drop the created tables, view data in those tables but without the ability to read or modify the data from existing tables?

-- Create the role senior_analyst

CREATE ROLE senior_analyst_adcon
WITH
    LOGIN
    PASSWORD 'testPassword2026!';


-- Grant permission to create objects in the public schema

GRANT CREATE
ON SCHEMA public
TO senior_analyst_adcon;


-- Login as senior_analyst

psql -h localhost -p 5432 -U senior_analyst_adcon -d adcon_movie_rental


--a. After role creation try to CREATE TABLE new_table (); It should work

CREATE TABLE new_table (
    test_id INT
);

--b. SELECT * FROM customer; it should fail

SELECT
    *
FROM
    customer;


-- Expected error:
-- ERROR: permission denied for table customer

/*===========================
LAB8 - 24/03/2026
============================*/

--Lab 8

--Q1. List the name and the last name in alphabetical order (on surname) 
--of all actors that have acted in the movie named ‘Agent Truman’. 
--The names should appear in a single column just the name of the actors, not the movie.

SELECT
    INITCAP(a.first_name || ' ' || a.last_name) AS "Actor Name"
FROM
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
    JOIN movie m ON ma.movie_id = m.movie_id
WHERE
    m.title = 'AGENT TRUMAN'
ORDER BY
    a.last_name ASC,
    a.first_name ASC;

--Q2. Previous query, displays a column of all actors in a movie, which is not well formatted.
--List the movie “Agent Truman” and all the actors as one row.
--The output should be exactly as below.

SELECT
    INITCAP(m.title) AS "Movie Title",
    STRING_AGG(
        INITCAP(a.first_name || ' ' || a.last_name),
        ', '
        ORDER BY a.last_name, a.first_name
    ) AS "Actors in the movie"
FROM
    actor a
    JOIN movie_actor ma ON a.actor_id = ma.actor_id
    JOIN movie m ON ma.movie_id = m.movie_id
WHERE
    m.title = 'AGENT TRUMAN'
GROUP BY
    m.title;

--Q3. Without using any wildcard (%, _ ) or LIKE/ILIKE, 
--write TWO methods (2 separate queries) to list in alphabetical order (last name)  
--all customers that have the last name starting with the letter “Y”.

-- Method 1: Using LEFT()

SELECT
    INITCAP(first_name || ' ' || last_name) AS "Customer Name"
FROM
    customer
WHERE
    LEFT(last_name, 1) = 'Y'
ORDER BY
    last_name ASC,
    first_name ASC;

-- Method 2: Using SUBSTRING()

SELECT
    INITCAP(first_name || ' ' || last_name) AS "Customer Name"
FROM
    customer
WHERE
    SUBSTRING(last_name FROM 1 FOR 1) = 'Y'
ORDER BY
    last_name ASC,
    first_name ASC;

--Q4. We know that in our database we have an actor and a customer 
--that have the same name as Grace, but we cannot remember their last name.
--Create a query that will list both actor and customer exactly as below,
--stating which one is the actor and which one is the customer.

SELECT
    'Customer' AS "Type",
    INITCAP(first_name || ' ' || last_name) AS "Name & Last Name"
FROM
    customer
WHERE
    first_name = 'GRACE'

UNION

SELECT
    'Actor' AS "Type",
    INITCAP(first_name || ' ' || last_name) AS "Name & Last Name"
FROM
    actor
WHERE
    first_name = 'GRACE';

--Q5. Similar to the previous query we have one actor and one customer 
--that have exactly the same name and last name with the initials JD.
--What is the full name? Show the query and output not just state the name.

SELECT
    INITCAP(a.first_name || ' ' || a.last_name) AS "Full Name"
FROM
    actor a
    JOIN customer c
        ON a.first_name = c.first_name
        AND a.last_name = c.last_name
WHERE
    LEFT(a.first_name, 1) = 'J'
    AND LEFT(a.last_name, 1) = 'D';

--Q6. We want to understand more about the movies that families are watching.
--The following categories are considered family movies: Animation, Children, Classics, Comedy, Family and Music.
--Create a query that calculates the total number of renting out of each category.

SELECT
    c.name AS "Category",
    COUNT(r.rental_id) AS "Rented Movies"
FROM
    category c
    JOIN movie_category mc ON c.category_id = mc.category_id
    JOIN movie m ON mc.movie_id = m.movie_id
    JOIN inventory i ON m.movie_id = i.movie_id
    JOIN rental r ON i.inventory_id = r.inventory_id
WHERE
    c.name IN (
        'Animation',
        'Children',
        'Classics',
        'Comedy',
        'Family',
        'Music'
    )
GROUP BY
    c.name
ORDER BY
    c.name;

/*===========================
LAB9 - 21/04/2026
============================*/

--Lab 9

--Q1. In the movie_rental database are some overdue rentals.
--List the overdue titles along with the customer name, last name 
--and phone number to give them a call to return the movies.
--List them by customer lastname.

SELECT
    INITCAP(m.title) AS "Movie Title",
    INITCAP(c.first_name) AS "Customer First Name",
    INITCAP(c.last_name) AS "Customer Last Name",
    a.phone AS "Phone Number"
FROM
    rental r
    JOIN customer c ON r.customer_id = c.customer_id
    JOIN address a ON c.address_id = a.address_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN movie m ON i.movie_id = m.movie_id
WHERE
    r.return_date IS NULL
ORDER BY
    c.last_name ASC,
    c.first_name ASC;

--Q2. Create a stored procedure (sp_add_new_actor) that will automatically insert a new actor.
--Insert your own name through stored procedure CALL.
--The procedure should take only two parameters (First Name & Last Name).

CREATE OR REPLACE PROCEDURE sp_add_new_actor(
    new_actor_first_name VARCHAR(45),
    new_actor_last_name VARCHAR(45)
)
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO actor (
        first_name,
        last_name
    )
    VALUES (
        new_actor_first_name,
        new_actor_last_name
    );

    RAISE NOTICE 'Actor % % has been added successfully',
        new_actor_first_name,
        new_actor_last_name;

END;
$$;

-- Call the stored procedure

CALL sp_add_new_actor(
    'Kamil',
    'Niznik'
);

--Q3. A new manager was appointed to the Movie Rental.
--He would like to see the top 5 categories total gross revenue for January per category.

SELECT
    c.name AS "Category",
    '£' || TO_CHAR(SUM(p.amount), 'FM999990.00') AS "Total Revenue"
FROM
    payment_p2022_01 p
    JOIN rental r ON p.rental_id = r.rental_id
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN movie m ON i.movie_id = m.movie_id
    JOIN movie_category mc ON m.movie_id = mc.movie_id
    JOIN category c ON mc.category_id = c.category_id
GROUP BY
    c.name
ORDER BY
    SUM(p.amount) DESC
LIMIT
    5;

--Q4. The manager would like to send a special thank you email to all customers 
--that have payments greater than twice the average payment amount in January.
--Return the amount, customer name, last name and email address 
--in an appropriate format to be printed out.

SELECT
    '£' || TO_CHAR(p.amount, 'FM999990.00') AS "Payment Amount",
    INITCAP(c.first_name) AS "Customer First Name",
    INITCAP(c.last_name) AS "Customer Last Name",
    LOWER(c.email) AS "Email Address"
FROM
    payment_p2022_01 p
    JOIN customer c ON p.customer_id = c.customer_id
WHERE
    p.amount > (
        SELECT
            AVG(amount) * 2
        FROM
            payment_p2022_01
    )
ORDER BY
    p.amount DESC,
    c.last_name ASC,
    c.first_name ASC;

--Q5. The manager knows that in this database there are only two stores 
--but he doesn't know in which city and country they are.
--List the city and country of the two stores and the income they had in January as pounds.

SELECT
    s.store_id AS "Store ID",
    ci.city AS "City",
    co.country AS "Country",
    '£' || TO_CHAR(SUM(p.amount), 'FM999990.00') AS "January Income"
FROM
    store s
    JOIN address a ON s.address_id = a.address_id
    JOIN city ci ON a.city_id = ci.city_id
    JOIN country co ON ci.country_id = co.country_id
    JOIN staff st ON s.store_id = st.store_id
    JOIN payment_p2022_01 p ON st.staff_id = p.staff_id
GROUP BY
    s.store_id,
    ci.city,
    co.country
ORDER BY
    s.store_id ASC;

--Q6. As the pandemic made people watch more movies at home, 
--the manager would like to know how many unique users have rented each genre.
--The manager would like to know which genres are most popular 
--by the number of unique rentals and not if a customer rented same movie from a category twice.

SELECT
    c.name AS "Genre",
    COUNT(DISTINCT r.customer_id) AS "Unique Customers"
FROM
    category c
    JOIN movie_category mc ON c.category_id = mc.category_id
    JOIN movie m ON mc.movie_id = m.movie_id
    JOIN inventory i ON m.movie_id = i.movie_id
    JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY
    c.name
ORDER BY
    "Unique Customers" DESC,
    c.name ASC;

--Q7. Now we have a better view of which genre is more popular 
--however what is the average rate of each genre?
--List from the most expensive genre to the cheapest.

SELECT
    c.name AS "Genre",
    '£' || TO_CHAR(ROUND(AVG(m.rental_rate), 2), 'FM999990.00') AS "Average Rental Rate"
FROM
    category c
    JOIN movie_category mc ON c.category_id = mc.category_id
    JOIN movie m ON mc.movie_id = m.movie_id
GROUP BY
    c.name
ORDER BY
    AVG(m.rental_rate) DESC,
    c.name ASC;

--Q8. Having movies returned on time is crucial for the business.
--The manager would like to have a statistic of how many movies 
--were returned on time, how many late and how many early.

SELECT
    CASE
        WHEN DATE(r.return_date) > DATE(r.rental_date + (m.rental_duration * INTERVAL '1 day'))
            THEN 'Late'
        WHEN DATE(r.return_date) < DATE(r.rental_date + (m.rental_duration * INTERVAL '1 day'))
            THEN 'Early'
        ELSE 'On Time'
    END AS "Return Status",
    COUNT(*) AS "Number of Rentals"
FROM
    rental r
    JOIN inventory i ON r.inventory_id = i.inventory_id
    JOIN movie m ON i.movie_id = m.movie_id
WHERE
    r.return_date IS NOT NULL
GROUP BY
    "Return Status"
ORDER BY
    "Number of Rentals" DESC;

--Q9. The new manager wants to offer a free renting to the top 5 customers 
--with the most purchases in July.
--List their name, email address, address, phone, city, country and the amount for July.

SELECT
    INITCAP(c.first_name || ' ' || c.last_name) AS "Customer Name",
    LOWER(c.email) AS "Email Address",
    a.address AS "Customer Address",
    a.phone AS "Phone",
    ci.city AS "City",
    co.country AS "Country",
    ROUND(SUM(p.amount), 2) AS "Total Amount"
FROM
    customer c
    JOIN address a ON c.address_id = a.address_id
    JOIN city ci ON a.city_id = ci.city_id
    JOIN country co ON ci.country_id = co.country_id
    JOIN payment_p2022_07 p ON c.customer_id = p.customer_id
GROUP BY
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    a.address,
    a.phone,
    ci.city,
    co.country
ORDER BY
    SUM(p.amount) DESC
LIMIT
    5;

--Challenge:
--Q3 is very useful for the business however, February was even a better month than January, in revenue.
--Now the manager would like to have the top five performing categories from January revenue and February side by side
--and the 3rd column to calculate the difference between two months in percentage.

WITH january_top_categories AS (
    SELECT
        c.category_id,
        c.name AS category,
        SUM(p.amount) AS january_revenue
    FROM
        payment_p2022_01 p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN movie m ON i.movie_id = m.movie_id
        JOIN movie_category mc ON m.movie_id = mc.movie_id
        JOIN category c ON mc.category_id = c.category_id
    GROUP BY
        c.category_id,
        c.name
    ORDER BY
        SUM(p.amount) DESC
    LIMIT
        5
),
february_revenue AS (
    SELECT
        c.category_id,
        SUM(p.amount) AS february_revenue
    FROM
        payment_p2022_02 p
        JOIN rental r ON p.rental_id = r.rental_id
        JOIN inventory i ON r.inventory_id = i.inventory_id
        JOIN movie m ON i.movie_id = m.movie_id
        JOIN movie_category mc ON m.movie_id = mc.movie_id
        JOIN category c ON mc.category_id = c.category_id
    GROUP BY
        c.category_id
)
SELECT
    j.category AS "Category",
    '£' || TO_CHAR(j.january_revenue, 'FM999990.00') AS "January Revenue",
    '£' || TO_CHAR(f.february_revenue, 'FM999990.00') AS "February Revenue",
    TO_CHAR(
        ROUND(((f.february_revenue - j.january_revenue) / j.january_revenue) * 100, 2),
        'FM999990.00'
    ) || '%' AS "Percentage Difference"
FROM
    january_top_categories j
    JOIN february_revenue f ON j.category_id = f.category_id
ORDER BY
    j.january_revenue DESC;

/*===========================
LAB10 - 28/04/2026
============================*/

--Lab 10

--Q1. Find the all time most popular movie along with the number of rentings.

SELECT
    INITCAP(m.title) AS "Movie Title",
    COUNT(r.rental_id) AS "Number of Rentings"
FROM
    movie m
    JOIN inventory i ON m.movie_id = i.movie_id
    JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    COUNT(r.rental_id) DESC
LIMIT
    1;

--Q2. Create a Top 10 Rank of the movies popularity based on their total renting.
--If a movie has the same number of rentals they will have the same rank.
--The query should stop at Rank 10 without displaying Rank 11.

WITH movie_rentals AS (
    SELECT
        INITCAP(m.title) AS "Movie Title",
        COUNT(r.rental_id) AS total_rentals
    FROM
        movie m
        JOIN inventory i ON m.movie_id = i.movie_id
        JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY
        m.movie_id,
        m.title
),
ranked_movies AS (
    SELECT
        total_rentals AS "Total Rentals",
        "Movie Title",
        DENSE_RANK() OVER (
            ORDER BY total_rentals DESC
        ) AS "Rank"
    FROM
        movie_rentals
)
SELECT
    "Total Rentals",
    "Movie Title",
    "Rank"
FROM
    ranked_movies
WHERE
    "Rank" <= 10
ORDER BY
    "Rank",
    "Movie Title";

--Q3. Does any movie belong to more than one genre?
--List each movie along with True or False 
--depending on whether the movie belongs to more than one category.

SELECT
    m.movie_id AS "Movie ID",
    INITCAP(m.title) AS "Movie Title",
    CASE
        WHEN COUNT(mc.category_id) > 1
            THEN TRUE
        ELSE FALSE
    END AS "More Than One Category"
FROM
    movie m
    JOIN movie_category mc ON m.movie_id = mc.movie_id
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    m.movie_id;

--Q4. We are planning to export our data to another database as a JSON export.
--Create a query that will return an array of the names of all actors 
--in the movies that have the 3 longest lists of actors.
--(similar to Lab 8 Q2 but using array instead of string)

SELECT
    INITCAP(m.title) AS "Movie Title",
    ARRAY_AGG(
        INITCAP(a.first_name || ' ' || a.last_name)
        ORDER BY a.last_name, a.first_name
    ) AS "Actors"
FROM
    movie m
    JOIN movie_actor ma ON m.movie_id = ma.movie_id
    JOIN actor a ON ma.actor_id = a.actor_id
GROUP BY
    m.movie_id,
    m.title
ORDER BY
    COUNT(ma.actor_id) DESC,
    m.title ASC
LIMIT
    3;

--Q5. Perhaps when you attempt the following query it will be after Christmas 
--however, through PostgreSQL generate a Christmas Tree that will look approximately as below.
--You don’t need a specific database.

SELECT
    REPEAT(' ', 10 - level) ||
    '*' ||
    REPEAT('.', (level * 2) - 3) ||
    CASE
        WHEN level = 1 THEN ''
        ELSE '*'
    END AS "Christmas Tree"
FROM
    GENERATE_SERIES(1, 10) AS level;

--Q6. Last query question of the LABs.
--Based on the movie_rental database, write the most complex query you can think of.
--This query ranks customers by total revenue, number of rentals, favourite genre,
--average payment, latest rental date and store used most often.

WITH all_payments AS (
    SELECT * FROM payment_p2022_01
    UNION ALL
    SELECT * FROM payment_p2022_02
    UNION ALL
    SELECT * FROM payment_p2022_03
    UNION ALL
    SELECT * FROM payment_p2022_04
    UNION ALL
    SELECT * FROM payment_p2022_05
    UNION ALL
    SELECT * FROM payment_p2022_06
    UNION ALL
    SELECT * FROM payment_p2022_07
),
customer_payments AS (
    SELECT
        c.customer_id,
        INITCAP(c.first_name || ' ' || c.last_name) AS customer_name,
        LOWER(c.email) AS email_address,
        SUM(p.amount) AS total_spent,
        AVG(p.amount) AS average_payment,
        COUNT(p.payment_id) AS number_of_payments
    FROM
        customer c
        JOIN all_payments p ON c.customer_id = p.customer_id
    GROUP BY
        c.customer_id,
        c.first_name,
        c.last_name,
        c.email
)
SELECT
    customer_id AS "Customer ID",
    customer_name AS "Customer Name",
    email_address AS "Email Address",
    '£' || TO_CHAR(total_spent, 'FM999990.00') AS "Total Spent",
    '£' || TO_CHAR(average_payment, 'FM999990.00') AS "Average Payment",
    number_of_payments AS "Number of Payments",
    DENSE_RANK() OVER (
        ORDER BY total_spent DESC
    ) AS "Revenue Rank"
FROM
    customer_payments
ORDER BY
    total_spent DESC
LIMIT
    20;