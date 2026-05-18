-- ============================================================
-- MadaBus 2035 — 01_schema.sql
-- Création de toutes les tables
-- ============================================================

CREATE DATABASE IF NOT EXISTS madabus CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE madabus;

-- ── UTILISATEURS (table de base commune) ──
CREATE TABLE IF NOT EXISTS utilisateurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    email VARCHAR(191) UNIQUE NOT NULL,
    mot_de_passe VARCHAR(255) NOT NULL,
    role ENUM('passager','chauffeur','admin') NOT NULL DEFAULT 'passager',
    est_actif BOOLEAN DEFAULT TRUE,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ── PASSAGERS ──
CREATE TABLE IF NOT EXISTS passagers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NOT NULL UNIQUE,
    telephone VARCHAR(20),
    cin VARCHAR(20),
    nombre_voyages INT DEFAULT 0,
    est_vip BOOLEAN DEFAULT FALSE,
    date_inscription TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
);

-- ── GARES ──
CREATE TABLE IF NOT EXISTS gares (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(150) NOT NULL,
    ville VARCHAR(100) NOT NULL,
    adresse TEXT,
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    capacite_bus INT DEFAULT 20
);

-- ── BUS ──
CREATE TABLE IF NOT EXISTS bus (
    id INT AUTO_INCREMENT PRIMARY KEY,
    immatriculation VARCHAR(20) UNIQUE NOT NULL,
    modele VARCHAR(100),
    capacite INT NOT NULL DEFAULT 45,
    etat ENUM('disponible','en_service','en_panne','maintenance') DEFAULT 'disponible',
    gare_id INT,
    FOREIGN KEY (gare_id) REFERENCES gares(id)
);

-- ── CHAUFFEURS ──
CREATE TABLE IF NOT EXISTS chauffeurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NOT NULL UNIQUE,
    cin VARCHAR(20) UNIQUE NOT NULL,
    numero_permis VARCHAR(30) UNIQUE NOT NULL,
    experience_annees INT DEFAULT 0,
    rang_actuel INT DEFAULT 0,
    derniere_affectation TIMESTAMP NULL,
    heures_totales INT DEFAULT 0,
    bus_id INT NULL,
    gare_id INT NULL,
    est_disponible BOOLEAN DEFAULT TRUE,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE,
    FOREIGN KEY (bus_id) REFERENCES bus(id),
    FOREIGN KEY (gare_id) REFERENCES gares(id)
);

-- ── TRAJETS ──
CREATE TABLE IF NOT EXISTS trajets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    gare_depart_id INT NOT NULL,
    gare_arrivee_id INT NOT NULL,
    ville_depart VARCHAR(100) NOT NULL,
    ville_arrivee VARCHAR(100) NOT NULL,
    date_depart DATETIME NOT NULL,
    date_arrivee_estimee DATETIME,
    prix_standard DECIMAL(10,2) NOT NULL,
    prix_vip DECIMAL(10,2),
    quorum INT DEFAULT 45,
    statut ENUM('planifie','en_attente_quorum','confirme','en_cours','termine','annule') DEFAULT 'planifie',
    bus_id INT,
    chauffeur_id INT,
    places_disponibles INT DEFAULT 45,
    FOREIGN KEY (gare_depart_id) REFERENCES gares(id),
    FOREIGN KEY (gare_arrivee_id) REFERENCES gares(id),
    FOREIGN KEY (bus_id) REFERENCES bus(id),
    FOREIGN KEY (chauffeur_id) REFERENCES chauffeurs(id)
);

-- ── RESERVATIONS ──
CREATE TABLE IF NOT EXISTS reservations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    passager_id INT NOT NULL,
    trajet_id INT NOT NULL,
    classe ENUM('standard','vip') DEFAULT 'standard',
    nombre_bagages INT DEFAULT 0,
    poids_bagages DECIMAL(5,2) DEFAULT 0,
    statut ENUM('en_attente','payee','confirmee','annulee','expiree') DEFAULT 'en_attente',
    date_reservation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_expiration_paiement TIMESTAMP NULL,
    montant_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (passager_id) REFERENCES passagers(id),
    FOREIGN KEY (trajet_id) REFERENCES trajets(id)
);

-- ── BILLETS ──
CREATE TABLE IF NOT EXISTS billets (
    id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL UNIQUE,
    numero_billet VARCHAR(50) UNIQUE NOT NULL,
    qr_code TEXT NOT NULL,
    numero_siege INT,
    est_pointe BOOLEAN DEFAULT FALSE,
    date_pointage TIMESTAMP NULL,
    date_emission TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (reservation_id) REFERENCES reservations(id)
);

-- ── PAIEMENTS ──
CREATE TABLE IF NOT EXISTS paiements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    reservation_id INT NOT NULL,
    montant DECIMAL(10,2) NOT NULL,
    methode ENUM('mvola','airtel_money','cash','carte') NOT NULL,
    statut ENUM('en_attente','valide','echoue','rembourse') DEFAULT 'en_attente',
    reference_externe VARCHAR(100),
    date_paiement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_expiration TIMESTAMP NULL,
    FOREIGN KEY (reservation_id) REFERENCES reservations(id)
);

-- ── URGENCES ──
CREATE TABLE IF NOT EXISTS urgences (
    id INT AUTO_INCREMENT PRIMARY KEY,
    passager_id INT NOT NULL,
    trajet_id INT,
    motif ENUM('medical','retard_justifie','famille','accident') NOT NULL,
    description TEXT,
    priorite INT DEFAULT 1,
    statut ENUM('en_attente','validee','refusee','traitee') DEFAULT 'en_attente',
    admin_validateur INT NULL,
    date_signalement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_traitement TIMESTAMP NULL,
    FOREIGN KEY (passager_id) REFERENCES passagers(id),
    FOREIGN KEY (trajet_id) REFERENCES trajets(id),
    FOREIGN KEY (admin_validateur) REFERENCES utilisateurs(id)
);

-- ── PANNES ──
CREATE TABLE IF NOT EXISTS pannes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    bus_id INT NOT NULL,
    chauffeur_id INT NOT NULL,
    trajet_id INT,
    description TEXT,
    localisation VARCHAR(255),
    latitude DECIMAL(10,7),
    longitude DECIMAL(10,7),
    statut ENUM('signalee','bus_secours_envoye','resolue') DEFAULT 'signalee',
    bus_secours_id INT NULL,
    remise_appliquee BOOLEAN DEFAULT FALSE,
    date_signalement TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    date_resolution TIMESTAMP NULL,
    FOREIGN KEY (bus_id) REFERENCES bus(id),
    FOREIGN KEY (chauffeur_id) REFERENCES chauffeurs(id),
    FOREIGN KEY (trajet_id) REFERENCES trajets(id),
    FOREIGN KEY (bus_secours_id) REFERENCES bus(id)
);

-- ── NOTIFICATIONS ──
CREATE TABLE IF NOT EXISTS notifications (
    id INT AUTO_INCREMENT PRIMARY KEY,
    utilisateur_id INT NOT NULL,
    type ENUM('reservation','paiement','depart','urgence','panne','general') NOT NULL,
    titre VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    est_lue BOOLEAN DEFAULT FALSE,
    date_envoi TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (utilisateur_id) REFERENCES utilisateurs(id) ON DELETE CASCADE
);

-- ── ARRÊTS INTERMÉDIAIRES ──
CREATE TABLE IF NOT EXISTS arrets_intermediaires (
    id INT AUTO_INCREMENT PRIMARY KEY,
    trajet_id INT NOT NULL,
    ville VARCHAR(100) NOT NULL,
    heure_estimee TIME,
    ordre_passage INT NOT NULL,
    FOREIGN KEY (trajet_id) REFERENCES trajets(id)
);

-- ── LOG LIBÉRATIONS SIÈGE ──
CREATE TABLE IF NOT EXISTS liberations_siege (
    id INT AUTO_INCREMENT PRIMARY KEY,
    billet_id INT NOT NULL,
    chauffeur_id INT NOT NULL,
    arret_id INT,
    date_liberation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (billet_id) REFERENCES billets(id),
    FOREIGN KEY (chauffeur_id) REFERENCES chauffeurs(id)
);