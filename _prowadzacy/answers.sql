-- Read-only reference answers. Run against the baseline dab schema.

-- Task 1.1
SELECT edition_id, course_id, starts_at, seat_limit FROM dab.editions ORDER BY edition_id;

-- Task 1.2
SELECT course_id, name, fee, round(fee * 1.10, 2) AS increased_fee FROM dab.courses ORDER BY course_id;

-- Task 1.3a
SELECT course_id FROM dab.courses WHERE fee BETWEEN 250 AND 500 AND hours >= 6 ORDER BY course_id;

-- Task 1.3b
SELECT course_id FROM dab.courses WHERE (course_id = 'K1' OR course_id = 'K3') AND fee < 250 ORDER BY course_id;

-- Task 1.3c
SELECT course_id FROM dab.courses WHERE course_id = 'K1' OR course_id = 'K3' AND fee < 250 ORDER BY course_id;

-- Task 1.4a
SELECT course_id, name FROM dab.courses WHERE course_id IN ('K1','K3') ORDER BY course_id;

-- Task 1.4b
SELECT course_id, name FROM dab.courses WHERE name ILIKE '%sql%' ORDER BY course_id;

-- Task 1.5a
SELECT participant_id, name FROM dab.participants WHERE email IS NULL ORDER BY participant_id;

-- Task 1.5b
SELECT participant_id, name, coalesce(email,'brak adresu') AS contact FROM dab.participants ORDER BY participant_id;

-- Task 1.6a
SELECT edition_id, starts_at FROM dab.editions ORDER BY starts_at, edition_id LIMIT 3;

-- Task 1.6b
SELECT edition_id, seat_limit FROM dab.editions ORDER BY seat_limit DESC, edition_id LIMIT 2;

-- Task 1.7
SELECT DISTINCT course_id FROM dab.editions ORDER BY course_id;

-- Task 1.8
SELECT edition_id, starts_at, ends_at, ends_at - starts_at AS duration FROM dab.editions WHERE starts_at >= TIMESTAMP '2027-02-01 00:00' AND starts_at < TIMESTAMP '2027-02-02 00:00' ORDER BY starts_at, edition_id;

-- Task 1.extra
SELECT course_id, CASE WHEN fee >= 400 THEN 'premium' ELSE 'standard' END AS price_group FROM dab.courses ORDER BY course_id;

-- Task 3.1
SELECT e.edition_id, c.name AS course_name, r.name AS room_name, i.name AS instructor_name, e.starts_at FROM dab.editions e JOIN dab.courses c ON c.course_id=e.course_id JOIN dab.rooms r ON r.room_id=e.room_id JOIN dab.instructors i ON i.instructor_id=e.instructor_id ORDER BY e.edition_id;

-- Task 3.2
SELECT p.participant_id, p.name FROM dab.participants p JOIN dab.enrollments n ON n.participant_id=p.participant_id WHERE n.edition_id='E1' AND n.status='confirmed' ORDER BY p.name, p.participant_id;

-- Task 3.3
SELECT c.course_id, c.name FROM dab.courses c LEFT JOIN dab.editions e ON e.course_id=c.course_id WHERE e.edition_id IS NULL ORDER BY c.course_id;

-- Task 3.4a
SELECT count(*), sum(fee), avg(fee), min(fee), max(fee) FROM dab.courses;

-- Task 3.4b
SELECT count(*), count(email) FROM dab.participants;

-- Task 3.4c
SELECT count(*), count(DISTINCT participant_id) FROM dab.enrollments WHERE status='confirmed';

-- Task 3.5
SELECT e.edition_id,e.seat_limit,count(n.participant_id) AS confirmed_count,e.seat_limit-count(n.participant_id) AS free_places FROM dab.editions e LEFT JOIN dab.enrollments n ON n.edition_id=e.edition_id AND n.status='confirmed' GROUP BY e.edition_id,e.seat_limit ORDER BY e.edition_id;

-- Task 3.6
SELECT e.edition_id,count(n.participant_id) AS confirmed_count FROM dab.editions e LEFT JOIN dab.enrollments n ON n.edition_id=e.edition_id AND n.status='confirmed' GROUP BY e.edition_id HAVING count(n.participant_id)>=2 ORDER BY e.edition_id;

-- Task 3.7
SELECT e.edition_id,c.name,count(n.participant_id)*c.fee AS catalog_total FROM dab.editions e JOIN dab.courses c ON c.course_id=e.course_id LEFT JOIN dab.enrollments n ON n.edition_id=e.edition_id AND n.status='confirmed' GROUP BY e.edition_id,c.name,c.fee ORDER BY e.edition_id;

-- Task 3.8
SELECT e.edition_id,CASE WHEN count(n.participant_id)>e.seat_limit THEN 'overbooked' WHEN count(n.participant_id)=e.seat_limit THEN 'full' ELSE 'available' END AS availability FROM dab.editions e LEFT JOIN dab.enrollments n ON n.edition_id=e.edition_id AND n.status='confirmed' GROUP BY e.edition_id,e.seat_limit ORDER BY e.edition_id;

-- Task 3.extra
SELECT c.course_id,count(e.edition_id),count(DISTINCT e.edition_id) FROM dab.courses c JOIN dab.editions e ON e.course_id=c.course_id JOIN dab.enrollments n ON n.edition_id=e.edition_id WHERE c.course_id='K1' GROUP BY c.course_id;

-- Task 4.1a
SELECT course_id,name,fee FROM dab.courses WHERE fee>(SELECT avg(fee) FROM dab.courses) ORDER BY course_id;

-- Task 4.1b
SELECT course_id,name,fee FROM dab.courses WHERE fee=(SELECT max(fee) FROM dab.courses) ORDER BY course_id;

-- Task 4.2
SELECT c.course_id,c.name FROM dab.courses c WHERE c.course_id IN (SELECT e.course_id FROM dab.editions e WHERE e.seat_limit>=4) ORDER BY c.course_id;

-- Task 4.3
SELECT p.participant_id,p.name FROM dab.participants p WHERE EXISTS (SELECT 1 FROM dab.enrollments n WHERE n.participant_id=p.participant_id AND n.status='confirmed') ORDER BY p.participant_id;

-- Task 4.4a
SELECT e.edition_id FROM dab.editions e WHERE NOT EXISTS (SELECT 1 FROM dab.enrollments n WHERE n.edition_id=e.edition_id) ORDER BY e.edition_id;

-- Task 4.4b
SELECT e.edition_id FROM dab.editions e WHERE NOT EXISTS (SELECT 1 FROM dab.enrollments n WHERE n.edition_id=e.edition_id AND n.status='confirmed') ORDER BY e.edition_id;

-- Task 4.4c
SELECT c.course_id FROM dab.courses c WHERE NOT EXISTS (SELECT 1 FROM dab.editions e WHERE e.course_id=c.course_id) ORDER BY c.course_id;

-- Task 4.5
WITH confirmed AS (SELECT edition_id,count(*) AS confirmed_count FROM dab.enrollments WHERE status='confirmed' GROUP BY edition_id) SELECT e.edition_id,e.seat_limit,coalesce(c.confirmed_count,0) AS confirmed_count,e.seat_limit-coalesce(c.confirmed_count,0) AS free_places FROM dab.editions e LEFT JOIN confirmed c ON c.edition_id=e.edition_id ORDER BY e.edition_id;

-- Task 4.7a
SELECT e.edition_id,e.seat_limit,r.capacity FROM dab.editions e JOIN dab.rooms r ON r.room_id=e.room_id WHERE e.seat_limit>r.capacity ORDER BY e.edition_id;

-- Task 4.7b
SELECT e.edition_id FROM dab.editions e LEFT JOIN dab.enrollments n ON n.edition_id=e.edition_id AND n.status='confirmed' GROUP BY e.edition_id,e.seat_limit HAVING count(n.participant_id)>e.seat_limit ORDER BY e.edition_id;

-- Task 4.extra1
SELECT 'E6' NOT IN ('E1',NULL) AS result;

-- Task 4.extra2
SELECT name FROM dab.participants UNION SELECT name FROM dab.instructors ORDER BY name;
