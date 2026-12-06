-- PostgreSQL acceptance checks. Raises an exception on a mismatch.
-- No baseline changes are committed. Run with psql -v ON_ERROR_STOP=1.
BEGIN;
DO $$
DECLARE
    actual bigint[];
    actual_ids text[];
BEGIN
    actual := ARRAY[(SELECT count(*) FROM dab.participants),
                    (SELECT count(*) FROM dab.instructors),
                    (SELECT count(*) FROM dab.rooms),
                    (SELECT count(*) FROM dab.courses),
                    (SELECT count(*) FROM dab.editions),
                    (SELECT count(*) FROM dab.enrollments)];
    IF actual <> ARRAY[6,3,2,4,6,8]::bigint[] THEN
        RAISE EXCEPTION 'Unexpected table counts: %', actual;
    END IF;
    SELECT array_agg(confirmed_count ORDER BY edition_id) INTO actual
    FROM (SELECT e.edition_id, count(n.participant_id) AS confirmed_count
          FROM dab.editions e LEFT JOIN dab.enrollments n
          ON n.edition_id=e.edition_id AND n.status='confirmed'
          GROUP BY e.edition_id) q;
    IF actual <> ARRAY[2,1,0,2,1,0]::bigint[] THEN
        RAISE EXCEPTION 'Unexpected confirmed counts: %', actual;
    END IF;
    SELECT array_agg(e.edition_id ORDER BY e.edition_id) INTO actual_ids
    FROM dab.editions e WHERE NOT EXISTS
    (SELECT 1 FROM dab.enrollments n WHERE n.edition_id=e.edition_id);
    IF actual_ids <> ARRAY['E6'] THEN RAISE EXCEPTION 'No-enrollment mismatch'; END IF;
    SELECT array_agg(e.edition_id ORDER BY e.edition_id) INTO actual_ids
    FROM dab.editions e WHERE NOT EXISTS
    (SELECT 1 FROM dab.enrollments n WHERE n.edition_id=e.edition_id AND n.status='confirmed');
    IF actual_ids <> ARRAY['E3','E6'] THEN RAISE EXCEPTION 'No-confirmed mismatch'; END IF;
    IF (SELECT sum(fee) FROM dab.courses) <> 1550 THEN RAISE EXCEPTION 'Fee mismatch'; END IF;
    IF (SELECT count(DISTINCT participant_id) FROM dab.enrollments WHERE status='confirmed') <> 5
        THEN RAISE EXCEPTION 'Distinct participant mismatch'; END IF;
    -- Each exception block is a subtransaction; a missing constraint must fail the check.
    BEGIN
        INSERT INTO dab.enrollments VALUES ('U99','E6','confirmed');
        RAISE EXCEPTION 'Missing FK';
    EXCEPTION WHEN foreign_key_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO dab.enrollments VALUES ('U1','E1','confirmed');
        RAISE EXCEPTION 'Missing composite PK';
    EXCEPTION WHEN unique_violation THEN NULL;
    END;
    BEGIN
        INSERT INTO dab.enrollments VALUES ('U6','E6','unknown');
        RAISE EXCEPTION 'Missing status CHECK';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    BEGIN
        UPDATE dab.editions SET seat_limit=0 WHERE edition_id='E1';
        RAISE EXCEPTION 'Missing limit CHECK';
    EXCEPTION WHEN check_violation THEN NULL;
    END;
    -- Audit detects this accepted cross-table violation; baseline checks do not block it.
    UPDATE dab.editions SET seat_limit=3 WHERE edition_id='E1';
    IF NOT EXISTS (SELECT 1 FROM dab.editions e JOIN dab.rooms r USING (room_id)
                   WHERE e.edition_id='E1' AND e.seat_limit>r.capacity) THEN
        RAISE EXCEPTION 'Capacity audit failed';
    END IF;
    UPDATE dab.editions SET seat_limit=2 WHERE edition_id='E1';
    INSERT INTO dab.enrollments VALUES ('U6','E1','confirmed');
    IF (SELECT count(*) FROM dab.enrollments WHERE edition_id='E1' AND status='confirmed') <> 3
        THEN RAISE EXCEPTION 'Overbooking audit setup failed'; END IF;
    RAISE NOTICE 'All baseline, constraint and audit checks passed';
END $$;
ROLLBACK;
