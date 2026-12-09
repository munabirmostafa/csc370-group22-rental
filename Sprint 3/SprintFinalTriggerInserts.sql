USE csc370_sprint1;

-- Base inserts for testing

-- INSERT CATEGORY
INSERT INTO Category (category_id, category_name)
VALUES
    (2, 'camera');

-- INSERT EQUIPMENT
INSERT INTO Equipment (equipment_id, name, serial_number, daily_rate, status, category_id)
VALUES
    (104, 'Sony FX3', 'XYZ3000', 85.00, 'rented', 2),
    (108, 'Canon EOS R5', 'CAM3004', 60.00, 'available', 2),
    (109, 'Sony A7 III', 'CAM3005', 55.00, 'available', 2),
    (110, 'Sony FX3', 'XYZ3001', 85.00, 'maintenance', 2);

-- INSERT CUSTOMER
INSERT INTO Customer (customer_id, name, email, phone)
VALUES
    (18, 'Sarah Smith', 'sarah@example.com', '250-555-1234');

-- INSERT RENTAL
INSERT INTO Rental (rental_id, customer_id, rental_date, expected_return_date, actual_return_date)
VALUES
    (20, 18, '2026-10-04', '2026-10-07', NULL);


-- TEST check_availability TRIGGER

SELECT * FROM Equipment;

-- NOT VALID
-- equipment id 110 is currently in maintance
INSERT INTO RentalItem (rental_id, equipment_id, rental_rate)
VALUES
    (20, 110, 85.00);

-- NOT VALID
-- equipment id 104 is currently being rented
INSERT INTO RentalItem (rental_id, equipment_id, rental_rate)
VALUES
    (20, 104, 85.00);

-- VALID
-- equipment id 109 is available
INSERT INTO RentalItem (rental_id, equipment_id, rental_rate)
VALUES
    (20, 109, 85.00);


-- TEST update_status_on_insert

SELECT * FROM Equipment;

INSERT INTO RentalItem (rental_id, equipment_id, rental_rate)
VALUES
    (20, 108, 85.00);

SELECT * FROM Equipment;


-- TEST update_status_on_delete

DELETE FROM RentalItem
WHERE
    rental_id = 20;

SELECT * FROM Equipment;