-- ============================================================
-- MadaBus 2035 — 03_donnees_initiales.sql (CORRIGÉ)
-- ============================================================

-- Assure-toi que le nom de la base est bien 'madabus' ou 'madabus_db'
USE madabus; 

-- Désactivation des contraintes pour insérer sans erreur
SET FOREIGN_KEY_CHECKS = 0;

-- Nettoyage des tables pour éviter les doublons ("Duplicate entry")
-- Ordre important : supprimer d'abord les tables dépendantes
DELETE FROM arrets_intermediaires;
DELETE FROM trajets;
DELETE FROM bus;
DELETE FROM gares;
DELETE FROM utilisateurs;

-- Réinitialiser les auto-increment
ALTER TABLE utilisateurs AUTO_INCREMENT = 1;
ALTER TABLE gares AUTO_INCREMENT = 1;
ALTER TABLE bus AUTO_INCREMENT = 1;
ALTER TABLE trajets AUTO_INCREMENT = 1;
ALTER TABLE arrets_intermediaires AUTO_INCREMENT = 1;

-- ── 1. LES GARES (Inclus les destinations de tes trajets) ──
INSERT INTO gares (id, nom, ville, adresse, latitude, longitude, capacite_bus) VALUES
(1, 'Gare Andohatapenaka', 'Antananarivo', 'Route d\'Andohatapenaka, Antananarivo', -18.9205, 47.4985, 30),
(2, 'Gare Ambodivona',      'Antananarivo', 'Ambodivona, Antananarivo',           -18.8936, 47.5228, 25),
(3, 'Gare Fasan\'ny Karana', 'Antananarivo', 'Fasan\'ny Karana, Antananarivo',    -18.9114, 47.5362, 20),
(4, 'Gare Toamasina',       'Toamasina',    'Toamasina Centre',                   -18.1492, 49.4023, 20),
(5, 'Gare Fianarantsoa',    'Fianarantsoa', 'Fianarantsoa Ville',                 -21.4536, 47.0857, 20),
(6, 'Gare Mahajanga',       'Mahajanga',    'Mahajanga Bord',                     -15.7167, 46.3167, 20),
(7, 'Gare Antsirabe',       'Antsirabe',    'Antsirabe Gare',                     -19.8659, 47.0333, 20),
(8, 'Gare Toliara',         'Toliara',      'Toliara Centre',                     -23.3540, 43.6690, 20);

-- ── 2. LES BUS ──
INSERT INTO bus (id, immatriculation, modele, capacite, etat, gare_id) VALUES
(1, 'IMM-001-TAN', 'Mercedes Sprinter 45', 45, 'disponible', 1),
(2, 'IMM-002-TAN', 'Toyota Coaster 40',    40, 'disponible', 1),
(3, 'IMM-003-TAN', 'Iveco Daily 35',       35, 'disponible', 2),
(4, 'IMM-004-TAN', 'Mercedes Sprinter 45', 45, 'disponible', 2),
(5, 'IMM-005-TAN', 'Hino Bus 50',          50, 'disponible', 3),
(6, 'SEC-001-TAN', 'Bus Secours 45',       45, 'disponible', 1);

-- ── 3. ADMIN PAR DÉFAUT ──
INSERT INTO utilisateurs (nom, prenom, email, mot_de_passe, role) VALUES
('Admin', 'MadaBus', 'admin@madabus.mg', '$2b$12$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMaT3n.2LQmZmvJQFpgKSRqvLy', 'admin');

-- ── 4. TRAJETS EXEMPLES (Syntaxe DATE_ADD corrigée) ──
INSERT INTO trajets (gare_depart_id, gare_arrivee_id, ville_depart, ville_arrivee, date_depart, date_arrivee_estimee, prix_standard, prix_vip, quorum, statut, bus_id, places_disponibles) VALUES
-- Tana (Gare 1) -> Toamasina (Gare 4)
(1, 4, 'Antananarivo', 'Toamasina',    
    NOW() + INTERVAL 1 DAY,   
    NOW() + INTERVAL 1 DAY + INTERVAL 5 HOUR, 25000, 40000, 45, 'planifie', 1, 45),

-- Tana (Gare 1) -> Fianarantsoa (Gare 5)
(1, 5, 'Antananarivo', 'Fianarantsoa', 
    NOW() + INTERVAL 1 DAY,   
    NOW() + INTERVAL 1 DAY + INTERVAL 7 HOUR, 30000, 50000, 45, 'planifie', 2, 45),

-- Tana (Gare 2) -> Mahajanga (Gare 6)
(2, 6, 'Antananarivo', 'Mahajanga',    
    NOW() + INTERVAL 2 DAY,   
    NOW() + INTERVAL 2 DAY + INTERVAL 9 HOUR, 35000, 55000, 40, 'planifie', 3, 40),

-- Tana (Gare 2) -> Antsirabe (Gare 7)
(2, 7, 'Antananarivo', 'Antsirabe',    
    NOW(),   
    NOW() + INTERVAL 3 HOUR, 15000, 25000, 35, 'en_cours', 4, 10),

-- Tana (Gare 3) -> Toliara (Gare 8)
(3, 8, 'Antananarivo', 'Toliara',      
    NOW() + INTERVAL 3 DAY,   
    NOW() + INTERVAL 3 DAY + INTERVAL 12 HOUR, 45000, 70000, 45, 'planifie', 5, 45);

-- Réactivation des contraintes
SET FOREIGN_KEY_CHECKS = 1;