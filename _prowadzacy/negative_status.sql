-- Intentional error: execute BEGIN, then the INSERT, then ROLLBACK separately.
BEGIN;
INSERT INTO projekt.enrollments VALUES ('U6','E6','unknown');
ROLLBACK;
