-- Intentional error: execute BEGIN, then the INSERT, then ROLLBACK separately.
BEGIN;
INSERT INTO projekt.editions VALUES ('E7','K1','S1','I1','2027-02-03 08:00','2027-02-03 10:00',0);
ROLLBACK;
