USE csc370_sprint1;

-- Sprint 3: Basic Security
 
-- Create three roles
CREATE ROLE IF NOT EXISTS
    'rental_admin',
    'rental_clerk',
    'inventory_viewer';

-- Administrator: full database access
GRANT ALL PRIVILEGES
ON csc370_sprint1.*
TO 'rental_admin';

-- Clerk: view database records
GRANT SELECT
ON csc370_sprint1.*
TO 'rental_clerk';

-- Clerk: create and update rentals
GRANT INSERT, UPDATE
ON csc370_sprint1.Rental
TO 'rental_clerk';

GRANT INSERT, UPDATE
ON csc370_sprint1.RentalItem
TO 'rental_clerk';

-- Viewer: only view inventory and categories
GRANT SELECT
ON csc370_sprint1.Equipment
TO 'inventory_viewer';

GRANT SELECT
ON csc370_sprint1.Category
TO 'inventory_viewer';

-- Verify assigned permissions
SHOW GRANTS FOR 'rental_admin';
SHOW GRANTS FOR 'rental_clerk';
SHOW GRANTS FOR 'inventory_viewer';