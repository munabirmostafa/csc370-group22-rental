
CREATE USER 'viewer_test'@'localhost'
IDENTIFIED BY RANDOM PASSWORD;

GRANT 'inventory_viewer'
TO 'viewer_test'@'localhost';

SET DEFAULT ROLE 'inventory_viewer'
TO 'viewer_test'@'localhost';