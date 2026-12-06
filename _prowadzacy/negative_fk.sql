-- Intentional error: execute BEGIN, then the INSERT, then ROLLBACK separately.
BEGIN;
INSERT INTO projekt.enrollments VALUES ('U99','E6','confirmed');
ROLLBACK;
