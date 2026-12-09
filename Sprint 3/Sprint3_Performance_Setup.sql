-- Sprint 3: Performance experiment setup

CREATE DATABASE csc370_performance;
USE csc370_performance;

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY CHECK (customer_id > 0),
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255),
    phone VARCHAR(30)
) ENGINE=InnoDB;

CREATE TABLE Category (
    category_id INT PRIMARY KEY CHECK (category_id > 0),
    category_name VARCHAR(100) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Equipment (
    equipment_id INT PRIMARY KEY CHECK (equipment_id > 0),
    category_id INT NOT NULL,
    name VARCHAR(100) NOT NULL,
    serial_number VARCHAR(100) NOT NULL UNIQUE,
    daily_rate DECIMAL(8 , 2 ) NOT NULL CHECK (daily_rate >= 0),
    status VARCHAR(20) NOT NULL,
    FOREIGN KEY (category_id)
        REFERENCES Category (category_id),
	CHECK (status IN (
		'available',
		'rented',
		'maintenance'
	))
) ENGINE=InnoDB;

CREATE TABLE Rental (
    rental_id INT PRIMARY KEY CHECK (rental_id > 0),
    customer_id INT NOT NULL,
    rental_date DATE NOT NULL,
    expected_return_date DATE NOT NULL,
    actual_return_date DATE,
    CHECK (expected_return_date >= rental_date),
    CHECK (actual_return_date >= rental_date OR actual_return_date is NULL),
    FOREIGN KEY (customer_id)
        REFERENCES Customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE RentalItem (
    rental_id INT NOT NULL,
    equipment_id INT NOT NULL,
    rental_rate DECIMAL(8, 2) NOT NULL CHECK (rental_rate >= 0),
    PRIMARY KEY (rental_id, equipment_id),
    FOREIGN KEY (rental_id) REFERENCES Rental(rental_id),
    FOREIGN KEY (equipment_id) REFERENCES Equipment(equipment_id)
) ENGINE=InnoDB;

-- Generate integers 0 through 49999 for reproducible sample data
DROP TEMPORARY TABLE IF EXISTS perf_sequence;
CREATE TEMPORARY TABLE perf_sequence (n INT PRIMARY KEY);

INSERT INTO perf_sequence (n)
WITH digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2
    UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8
    UNION ALL SELECT 9
)
SELECT a.d + 10*b.d + 100*c.d + 1000*d.d + 10000*e.d
FROM digits AS a
CROSS JOIN digits AS b
CROSS JOIN digits AS c
CROSS JOIN digits AS d
CROSS JOIN digits AS e
WHERE e.d < 5;

SELECT COUNT(*) AS sequence_records FROM perf_sequence;

-- Insert the same four equipment categories as Sprint 1
INSERT INTO Category (category_id, category_name)
VALUES (2, 'camera'), (3, 'microphone'), (4, 'lighting'), (5, 'support');

-- Generate 1000 synthetic customers
INSERT INTO Customer (customer_id, name, email, phone)
SELECT n + 1,
       CONCAT('Test Customer ', n + 1),
       CONCAT('customer', n + 1, '@example.com'),
       NULL
FROM perf_sequence
WHERE n < 1000;

SELECT COUNT(*) AS customer_records FROM Customer;
SELECT COUNT(*) AS category_records FROM Category;

-- Generate 10000 equipment items with unique serial numbers and varied rates
INSERT INTO Equipment (equipment_id, category_id, name, serial_number, daily_rate, status)
SELECT n + 1,
       2 + MOD(n, 4),
       CONCAT('Test Equipment ', n + 1),
       CONCAT('PERF-', LPAD(n + 1, 5, '0')),
       10 + MOD(n * 37, 500),
       CASE
           WHEN MOD(n, 5) = 0 THEN 'rented'
           WHEN MOD(n, 5) = 1 THEN 'maintenance'
           ELSE 'available'
       END
FROM perf_sequence
WHERE n < 10000;

SELECT COUNT(*) AS equipment_records FROM Equipment;

-- Generate 50000 rentals across five years.
-- Each item has one rental per year; the last rental for rented items is open.
INSERT INTO Rental (rental_id, customer_id, rental_date, expected_return_date, actual_return_date)
SELECT n + 1,
       1 + MOD(n, 1000),
       start_date,
       DATE_ADD(start_date, INTERVAL 3 DAY),
       CASE WHEN n >= 40000 AND MOD(n, 5) = 0 THEN NULL
            ELSE DATE_ADD(start_date, INTERVAL 3 DAY)
       END
FROM (
    SELECT n,
           CASE WHEN n >= 40000 AND MOD(n, 5) = 0 THEN DATE '2026-11-30'
                ELSE DATE_ADD('2022-01-01', INTERVAL (365 * FLOOR(n / 10000) + MOD(n * 37, 330)) DAY)
           END AS start_date
    FROM perf_sequence
) AS dates;

SELECT COUNT(*) AS rental_records FROM Rental;

-- Generate one rental-item record for every rental
INSERT INTO RentalItem (rental_id, equipment_id, rental_rate)
SELECT s.n + 1, e.equipment_id, e.daily_rate
FROM perf_sequence AS s
JOIN Equipment AS e ON e.equipment_id = 1 + MOD(s.n, 10000);

DROP TEMPORARY TABLE perf_sequence;

-- Refresh optimizer statistics before performance testing
ANALYZE TABLE Equipment, Rental, RentalItem;

-- Verify the size of the experimental dataset
SELECT 'Customer' AS table_name, COUNT(*) AS total_records FROM Customer
UNION ALL
SELECT 'Category', COUNT(*) FROM Category
UNION ALL
SELECT 'Equipment', COUNT(*) FROM Equipment
UNION ALL
SELECT 'Rental', COUNT(*) FROM Rental
UNION ALL
SELECT 'RentalItem', COUNT(*) FROM RentalItem;
