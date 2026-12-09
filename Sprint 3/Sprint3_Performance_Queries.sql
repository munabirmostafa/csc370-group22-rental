USE csc370_performance;

-- Experiment 1: Find available equipment costing less than $50 per day
-- Before indexing

EXPLAIN
SELECT equipment_id, name, daily_rate
FROM Equipment
WHERE status = 'available'
    AND daily_rate < 50
ORDER BY daily_rate;

EXPLAIN ANALYZE
SELECT equipment_id, name, daily_rate
FROM Equipment
WHERE status = 'available'
    AND daily_rate < 50
ORDER BY daily_rate;

-- Create a composite index on status and daily_rate

CREATE INDEX idx_equipment_status_rate
ON Equipment(status, daily_rate);

ANALYZE TABLE Equipment;

-- Experiment 1: After indexing

EXPLAIN
SELECT equipment_id, name, daily_rate
FROM Equipment
WHERE status = 'available'
    AND daily_rate < 50
ORDER BY daily_rate;

EXPLAIN ANALYZE
SELECT equipment_id, name, daily_rate
FROM Equipment
WHERE status = 'available'
    AND daily_rate < 50
ORDER BY daily_rate;

-- Experiment 2: Find rentals during October 2026
-- Before indexing

EXPLAIN
SELECT *
FROM Rental
WHERE rental_date >= '2026-10-01'
    AND rental_date < '2026-11-01';

EXPLAIN ANALYZE
SELECT *
FROM Rental
WHERE rental_date >= '2026-10-01'
    AND rental_date < '2026-11-01';

-- Create an index on rental_date

CREATE INDEX idx_rental_date
ON Rental(rental_date);

ANALYZE TABLE Rental;

-- Experiment 2: After indexing

EXPLAIN
SELECT *
FROM Rental
WHERE rental_date >= '2026-10-01'
    AND rental_date < '2026-11-01';

EXPLAIN ANALYZE
SELECT *
FROM Rental
WHERE rental_date >= '2026-10-01'
    AND rental_date < '2026-11-01';
-- Experiment 3: Find a customer's rental history
-- Before adding the composite index

EXPLAIN
SELECT c.name AS customer_name,
       r.rental_id,
       r.rental_date,
       e.name AS equipment_name
FROM Customer AS c
JOIN Rental AS r
    ON c.customer_id = r.customer_id
JOIN RentalItem AS ri
    ON r.rental_id = ri.rental_id
JOIN Equipment AS e
    ON ri.equipment_id = e.equipment_id
WHERE c.customer_id = 44
    AND r.rental_date >= '2026-10-01'
    AND r.rental_date < '2026-11-01';

EXPLAIN ANALYZE
SELECT c.name AS customer_name,
       r.rental_id,
       r.rental_date,
       e.name AS equipment_name
FROM Customer AS c
JOIN Rental AS r
    ON c.customer_id = r.customer_id
JOIN RentalItem AS ri
    ON r.rental_id = ri.rental_id
JOIN Equipment AS e
    ON ri.equipment_id = e.equipment_id
WHERE c.customer_id = 44
    AND r.rental_date >= '2026-10-01'
    AND r.rental_date < '2026-11-01';

-- Create a composite index on customer_id and rental_date

CREATE INDEX idx_rental_customer_date
ON Rental(customer_id, rental_date);

ANALYZE TABLE Rental;

-- Experiment 3: After adding the composite index

EXPLAIN
SELECT c.name AS customer_name,
       r.rental_id,
       r.rental_date,
       e.name AS equipment_name
FROM Customer AS c
JOIN Rental AS r
    ON c.customer_id = r.customer_id
JOIN RentalItem AS ri
    ON r.rental_id = ri.rental_id
JOIN Equipment AS e
    ON ri.equipment_id = e.equipment_id
WHERE c.customer_id = 44
    AND r.rental_date >= '2026-10-01'
    AND r.rental_date < '2026-11-01';

EXPLAIN ANALYZE
SELECT c.name AS customer_name,
       r.rental_id,
       r.rental_date,
       e.name AS equipment_name
FROM Customer AS c
JOIN Rental AS r
    ON c.customer_id = r.customer_id
JOIN RentalItem AS ri
    ON r.rental_id = ri.rental_id
JOIN Equipment AS e
    ON ri.equipment_id = e.equipment_id
WHERE c.customer_id = 44
    AND r.rental_date >= '2026-10-01'
    AND r.rental_date < '2026-11-01';