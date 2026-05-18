-- ============================================================
-- MadaBus 2035 — 04_vues.sql
-- Vues stats admin
-- ============================================================
USE madabus;

-- Vue: statistiques globales
CREATE OR REPLACE VIEW v_stats_globales AS
SELECT
    (SELECT COUNT(*) FROM trajets WHERE statut NOT IN ('annule')) AS total_trajets,
    (SELECT COUNT(*) FROM reservations WHERE statut IN ('payee','confirmee'))   AS total_reservations,
    (SELECT COUNT(*) FROM passagers)   AS total_passagers,
    (SELECT COUNT(*) FROM chauffeurs)  AS total_chauffeurs,
    (SELECT COUNT(*) FROM bus WHERE etat = 'disponible') AS bus_disponibles,
    (SELECT COUNT(*) FROM urgences WHERE statut = 'en_attente') AS urgences_en_attente,
    (SELECT COUNT(*) FROM pannes WHERE statut = 'signalee')     AS pannes_actives,
    (SELECT COALESCE(SUM(montant),0) FROM paiements WHERE statut = 'valide' AND DATE(date_paiement) = CURDATE()) AS recettes_jour;

-- Vue: trajets avec taux de remplissage
CREATE OR REPLACE VIEW v_trajets_remplissage AS
SELECT
    t.id, t.ville_depart, t.ville_arrivee, t.date_depart, t.statut,
    t.prix_standard, t.quorum, t.places_disponibles,
    b.immatriculation AS bus,
    CONCAT(u.prenom,' ',u.nom) AS chauffeur,
    (t.quorum - t.places_disponibles) AS places_vendues,
    ROUND(((t.quorum - t.places_disponibles) / t.quorum) * 100, 1) AS taux_remplissage_pct,
    CASE WHEN (t.quorum - t.places_disponibles) >= t.quorum THEN 'QUORUM ATTEINT' ELSE 'EN ATTENTE' END AS quorum_statut
FROM trajets t
LEFT JOIN bus b ON t.bus_id = b.id
LEFT JOIN chauffeurs c ON t.chauffeur_id = c.id
LEFT JOIN utilisateurs u ON c.utilisateur_id = u.id;

-- Vue: passagers avec historique
CREATE OR REPLACE VIEW v_passagers_detail AS
SELECT
    p.id, u.nom, u.prenom, u.email, p.telephone, p.cin,
    p.nombre_voyages, p.est_vip,
    COUNT(r.id) AS reservations_total,
    SUM(CASE WHEN r.statut = 'payee' THEN r.montant_total ELSE 0 END) AS total_depense
FROM passagers p
JOIN utilisateurs u ON p.utilisateur_id = u.id
LEFT JOIN reservations r ON p.id = r.passager_id
GROUP BY p.id, u.nom, u.prenom, u.email, p.telephone, p.cin, p.nombre_voyages, p.est_vip;

-- Vue: rang chauffeurs (pour le Heap)
CREATE OR REPLACE VIEW v_rang_chauffeurs AS
SELECT
    c.id, CONCAT(u.prenom,' ',u.nom) AS chauffeur,
    c.rang_actuel, c.heures_totales, c.experience_annees,
    c.est_disponible, c.derniere_affectation,
    b.immatriculation AS bus_actuel
FROM chauffeurs c
JOIN utilisateurs u ON c.utilisateur_id = u.id
LEFT JOIN bus b ON c.bus_id = b.id
ORDER BY c.heures_totales ASC, c.rang_actuel ASC;