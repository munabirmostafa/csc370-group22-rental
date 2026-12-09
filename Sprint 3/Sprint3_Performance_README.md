To reproduce the results, use MySQL 8.4.

1. Run Sprint3_Performance_Setup.sql in one session to create the test database. The database csc370_performance must not already exist. Stop if an error occurs.
2. Check that the dataset contains 111,004 records: 1,000 customers, 4 categories, 10,000 equipment items, 50,000 rentals and 50,000 rental items.
3. Run Sprint3_Performance_Queries.sql in order to compare the queries before and after indexing.
4. Compare the EXPLAIN and EXPLAIN ANALYZE results with the screenshots in Performance_Results. The expected matching row counts are 480, 758 and 1 for experiments 1, 2 and 3 respectively. Execution times may vary.

To repeat the experiments, use a new database name in copies of both SQL files. Do not rerun them on the existing test database.

The experiments were successfully completed after resuming the initial setup. The combined setup script has not yet been tested in a single fresh run.
