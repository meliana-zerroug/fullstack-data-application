
DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    BEGIN
        INSERT INTO avis (reservation_id, note) VALUES (1, 6);
        RAISE EXCEPTION 'TEST FAILED: une note à 6 a été acceptée';
    EXCEPTION WHEN check_violation THEN
        GET STACKED DIAGNOSTICS constraint_name = CONSTRAINT_NAME;
        IF constraint_name <> 'chk_avis_note' THEN
            RAISE EXCEPTION 'TEST FAILED: contrainte attendue chk_avis_note, obtenue %', constraint_name;
        END IF;
        RAISE NOTICE 'OK: note à 6 refusée par %', constraint_name;
    END;
END $$;

DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    BEGIN
        INSERT INTO avis (reservation_id, note) VALUES (1, 5);
        INSERT INTO avis (reservation_id, note) VALUES (1, 4);
        RAISE EXCEPTION 'TEST FAILED: deux avis pour la même réservation ont été acceptés';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS constraint_name = CONSTRAINT_NAME;
        IF constraint_name <> 'uq_avis_reservation_id' THEN
            RAISE EXCEPTION 'TEST FAILED: contrainte attendue uq_avis_reservation_id, obtenue %', constraint_name;
        END IF;
        RAISE NOTICE 'OK: avis en double refusé par %', constraint_name;
    END;
END $$;

DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    BEGIN
        INSERT INTO tags (label) VALUES ('sport');
        INSERT INTO tags (label) VALUES ('sport');
        RAISE EXCEPTION 'TEST FAILED: deux tags de même libellé ont été acceptés';
    EXCEPTION WHEN unique_violation THEN
        GET STACKED DIAGNOSTICS constraint_name = CONSTRAINT_NAME;
        IF constraint_name <> 'uq_tags_label' THEN
            RAISE EXCEPTION 'TEST FAILED: contrainte attendue uq_tags_label, obtenue %', constraint_name;
        END IF;
        RAISE NOTICE 'OK: tag en double refusé par %', constraint_name;
    END;
END $$;

DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    BEGIN
        INSERT INTO avis (reservation_id, note) VALUES (999999, 5);
        RAISE EXCEPTION 'TEST FAILED: un avis sur une réservation inexistante a été accepté';
    EXCEPTION WHEN foreign_key_violation THEN
        GET STACKED DIAGNOSTICS constraint_name = CONSTRAINT_NAME;
        IF constraint_name <> 'fk_avis_reservation' THEN
            RAISE EXCEPTION 'TEST FAILED: contrainte attendue fk_avis_reservation, obtenue %', constraint_name;
        END IF;
        RAISE NOTICE 'OK: réservation inexistante refusée par %', constraint_name;
    END;
END $$;

DO $$
DECLARE
    constraint_name TEXT;
BEGIN
    BEGIN
        INSERT INTO reservations (item_id, borrower_id, date_debut, date_fin, statut)
        VALUES (1, 2, '2026-10-01', '2026-10-05', 'active');
        INSERT INTO reservations (item_id, borrower_id, date_debut, date_fin, statut)
        VALUES (1, 3, '2026-10-04', '2026-10-07', 'active');
        RAISE EXCEPTION 'TEST FAILED: deux réservations actives qui se chevauchent ont été acceptées';
    EXCEPTION WHEN exclusion_violation THEN
        GET STACKED DIAGNOSTICS constraint_name = CONSTRAINT_NAME;
        IF constraint_name <> 'ex_reservations_no_overlap' THEN
            RAISE EXCEPTION 'TEST FAILED: contrainte attendue ex_reservations_no_overlap, obtenue %', constraint_name;
        END IF;
        RAISE NOTICE 'OK: chevauchement refusé par %', constraint_name;
    END;
END $$;
