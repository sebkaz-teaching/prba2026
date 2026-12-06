-- Requires schema projekt from block 2.
CREATE OR REPLACE VIEW projekt.edition_places AS
WITH confirmed AS (SELECT edition_id,count(*) AS confirmed_count FROM dab.enrollments WHERE status='confirmed' GROUP BY edition_id) SELECT e.edition_id,e.seat_limit,coalesce(c.confirmed_count,0) AS confirmed_count,e.seat_limit-coalesce(c.confirmed_count,0) AS free_places FROM dab.editions e LEFT JOIN confirmed c ON c.edition_id=e.edition_id;
CREATE OR REPLACE VIEW projekt.own_edition_places AS
WITH confirmed AS (SELECT edition_id,count(*) AS confirmed_count FROM projekt.enrollments WHERE status='confirmed' GROUP BY edition_id) SELECT e.edition_id,e.seat_limit,coalesce(c.confirmed_count,0) AS confirmed_count,e.seat_limit-coalesce(c.confirmed_count,0) AS free_places FROM projekt.editions e LEFT JOIN confirmed c ON c.edition_id=e.edition_id;
SELECT * FROM projekt.own_edition_places ORDER BY edition_id;
