-- ============================================================
-- MadaBus 2035 — 02_contraintes.sql
-- Index de performance
-- ============================================================
USE madabus;

CREATE INDEX idx_reservations_passager ON reservations(passager_id);
CREATE INDEX idx_reservations_trajet   ON reservations(trajet_id);
CREATE INDEX idx_reservations_statut   ON reservations(statut);
CREATE INDEX idx_trajets_date          ON trajets(date_depart);
CREATE INDEX idx_trajets_villes        ON trajets(ville_depart, ville_arrivee);
CREATE INDEX idx_billets_numero        ON billets(numero_billet);
CREATE INDEX idx_paiements_reservation ON paiements(reservation_id);
CREATE INDEX idx_urgences_statut       ON urgences(statut);
CREATE INDEX idx_pannes_bus            ON pannes(bus_id);
CREATE INDEX idx_notifs_utilisateur    ON notifications(utilisateur_id, est_lue);