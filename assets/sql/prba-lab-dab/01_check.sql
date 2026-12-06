SELECT current_database(), current_user, version();
SELECT 'participants' AS object, count(*) FROM dab.participants
UNION ALL SELECT 'instructors', count(*) FROM dab.instructors
UNION ALL SELECT 'rooms', count(*) FROM dab.rooms
UNION ALL SELECT 'courses', count(*) FROM dab.courses
UNION ALL SELECT 'editions', count(*) FROM dab.editions
UNION ALL SELECT 'enrollments', count(*) FROM dab.enrollments;
SELECT status, count(*) FROM dab.enrollments GROUP BY status ORDER BY status;
