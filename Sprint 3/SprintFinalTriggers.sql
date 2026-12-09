USE csc370_sprint1;

-- Causes error when a rentalitem is being placed that contains equipment that is not 'available'
DELIMITER //
CREATE TRIGGER check_availability
BEFORE INSERT ON RentalItem
FOR EACH ROW
BEGIN
    IF NOT EXISTS (
        SELECT *
        FROM Equipment
        WHERE equipment_id = NEW.equipment_id
        AND status = 'available'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Item is not available for rental';
    END IF;
END //
DELIMITER ;


-- When a rentalitem is placed, set equpment in that rentalitem to be 'rented'
CREATE TRIGGER update_status_on_insert
AFTER INSERT ON RentalItem
FOR EACH ROW
    UPDATE Equipment
    SET status = 'rented'
    WHERE equipment_id = NEW.equipment_id;


-- When a rentalitem is deleted, set equpment in that rentalitem to be 'available'
CREATE TRIGGER update_status_on_delete
AFTER DELETE ON RentalItem
FOR EACH ROW
    UPDATE Equipment
    SET status = 'available'
    WHERE equipment_id = OLD.equipment_id;