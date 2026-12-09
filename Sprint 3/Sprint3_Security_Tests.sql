-- Run as viewer_test, not root.

-- Verify active user and role
SELECT CURRENT_USER(), CURRENT_ROLE();

-- Test 1: Expected success
SELECT * FROM csc370_sprint1.Equipment;

-- Test 2: Expected error 1142
SELECT * FROM csc370_sprint1.Customer;

-- Test 3: Expected error 1142
UPDATE csc370_sprint1.Equipment
SET daily_rate = 100
WHERE 1 = 0;