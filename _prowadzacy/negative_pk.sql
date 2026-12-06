-- Intentional error: execute BEGIN, then the INSERT, then ROLLBACK separately.
BEGIN;
INSERT INTO projekt.enrollments VALUES ('U1','E1','confirmed');
ROLLBACK;
