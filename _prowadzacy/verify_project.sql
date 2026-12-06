-- Run after 20_project_solution.sql and 40_views_solution.sql.
BEGIN;
DO $$
BEGIN
    IF EXISTS (
        (SELECT * FROM dab.editions EXCEPT SELECT * FROM projekt.editions)
        UNION ALL
        (SELECT * FROM projekt.editions EXCEPT SELECT * FROM dab.editions)
    ) THEN RAISE EXCEPTION 'Project editions differ from baseline'; END IF;
    IF EXISTS (
        (SELECT * FROM dab.enrollments EXCEPT SELECT * FROM projekt.enrollments)
        UNION ALL
        (SELECT * FROM projekt.enrollments EXCEPT SELECT * FROM dab.enrollments)
    ) THEN RAISE EXCEPTION 'Project enrollments differ from baseline'; END IF;
    IF EXISTS (
        (SELECT * FROM projekt.edition_places EXCEPT SELECT * FROM projekt.own_edition_places)
        UNION ALL
        (SELECT * FROM projekt.own_edition_places EXCEPT SELECT * FROM projekt.edition_places)
    ) THEN RAISE EXCEPTION 'Project report differs from reference report'; END IF;
    UPDATE projekt.enrollments SET status='cancelled'
    WHERE participant_id='U2' AND edition_id='E1';
    IF (SELECT free_places FROM projekt.own_edition_places WHERE edition_id='E1') <> 1
    THEN RAISE EXCEPTION 'Own report does not follow project data'; END IF;
    IF (SELECT free_places FROM projekt.edition_places WHERE edition_id='E1') <> 0
    THEN RAISE EXCEPTION 'Reference report unexpectedly changed'; END IF;
    RAISE NOTICE 'Project reconstruction and view isolation checks passed';
END $$;
ROLLBACK;
