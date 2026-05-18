-- ============================================================
-- MadaBus 2035 — 05_procedures.sql
-- Procédures stockées (quorum, libération, etc.)
-- ============================================================
USE madabus;

DELIMITER //

-- Vérifie et confirme le départ si quorum atteint
CREATE PROCEDURE sp_verifier_quorum(IN p_trajet_id INT, OUT p_quorum_atteint BOOLEAN)
BEGIN
    DECLARE v_places_vendues INT;
    DECLARE v_quorum INT;
    DECLARE v_statut VARCHAR(30);

    SELECT (quorum - places_disponibles), quorum, statut
    INTO v_places_vendues, v_quorum, v_statut
    FROM trajets WHERE id = p_trajet_id;

    IF v_places_vendues >= v_quorum AND v_statut = 'en_attente_quorum' THEN
        UPDATE trajets SET statut = 'confirme' WHERE id = p_trajet_id;
        SET p_quorum_atteint = TRUE;

        -- Notifier les passagers
        INSERT INTO notifications (utilisateur_id, type, titre, message)
        SELECT p.utilisateur_id, 'depart',
               'Départ Confirmé!',
               CONCAT('Votre trajet #', p_trajet_id, ' est confirmé. Bon voyage!')
        FROM reservations r
        JOIN passagers p ON r.passager_id = p.id
        WHERE r.trajet_id = p_trajet_id AND r.statut IN ('payee','confirmee');
    ELSE
        SET p_quorum_atteint = FALSE;
    END IF;
END //

-- Libère un siège après dépôt d'un passager
CREATE PROCEDURE sp_liberer_siege(IN p_billet_id INT, IN p_chauffeur_id INT)
BEGIN
    DECLARE v_trajet_id INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION ROLLBACK;

    START TRANSACTION;
        -- Marquer billet comme pointé/déposé
        UPDATE billets SET est_pointe = TRUE, date_pointage = NOW()
        WHERE id = p_billet_id AND est_pointe = FALSE;

        -- Récupérer trajet
        SELECT t.id INTO v_trajet_id
        FROM billets bi
        JOIN reservations r ON bi.reservation_id = r.id
        JOIN trajets t ON r.trajet_id = t.id
        WHERE bi.id = p_billet_id;

        -- Incrémenter places disponibles
        UPDATE trajets SET places_disponibles = places_disponibles + 1
        WHERE id = v_trajet_id;

        -- Logger la libération
        INSERT INTO liberations_siege (billet_id, chauffeur_id)
        VALUES (p_billet_id, p_chauffeur_id);
    COMMIT;
END //

-- Expirer les réservations non payées (à appeler via cron)
CREATE PROCEDURE sp_expirer_reservations()
BEGIN
    UPDATE reservations
    SET statut = 'expiree'
    WHERE statut = 'en_attente'
      AND date_expiration_paiement IS NOT NULL
      AND date_expiration_paiement < NOW();

    -- Libérer les places correspondantes
    UPDATE trajets t
    JOIN (
        SELECT trajet_id, COUNT(*) AS cnt
        FROM reservations
        WHERE statut = 'expiree'
          AND DATE(date_expiration_paiement) = CURDATE()
        GROUP BY trajet_id
    ) exp ON t.id = exp.trajet_id
    SET t.places_disponibles = t.places_disponibles + exp.cnt;
END //

DELIMITER ;