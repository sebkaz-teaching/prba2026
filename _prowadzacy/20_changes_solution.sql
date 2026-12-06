-- Run after 20_project_solution.sql. All changes are rolled back.
BEGIN;
INSERT INTO projekt.participants (participant_id,name,email) VALUES ('U7','Gaja',NULL);
INSERT INTO projekt.enrollments (participant_id,edition_id,status) VALUES ('U7','E6','confirmed');
SELECT * FROM projekt.enrollments WHERE participant_id='U7';
ROLLBACK;
BEGIN;
SELECT * FROM projekt.enrollments WHERE participant_id='U2' AND edition_id='E1';
UPDATE projekt.enrollments SET status='cancelled'
WHERE participant_id='U2' AND edition_id='E1' RETURNING *;
SELECT * FROM projekt.enrollments WHERE participant_id='U2' ORDER BY edition_id;
ROLLBACK;
BEGIN;
DELETE FROM projekt.enrollments WHERE participant_id='U2' AND edition_id='E2' RETURNING *;
SELECT * FROM projekt.participants WHERE participant_id='U2';
ROLLBACK;
