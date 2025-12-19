-- =====================================================
-- Script de Création des Tables - Base de Données Opérationnelle
-- Système de Gestion de Santé
-- =====================================================

-- Suppression des tables si elles existent (dans l'ordre inverse des dépendances)
DROP TABLE IF EXISTS ANALYSE CASCADE;
DROP TABLE IF EXISTS PRESCRIPTION_MEDICAMENT CASCADE;
DROP TABLE IF EXISTS MEDICAMENT CASCADE;
DROP TABLE IF EXISTS PRESCRIPTION CASCADE;
DROP TABLE IF EXISTS RENDEZ_VOUS CASCADE;
DROP TABLE IF EXISTS TYPE_SOIN CASCADE;
DROP TABLE IF EXISTS LABORATOIRE CASCADE;
DROP TABLE IF EXISTS PROFESSIONNEL CASCADE;
DROP TABLE IF EXISTS ETABLISSEMENT CASCADE;
DROP TABLE IF EXISTS PATIENT CASCADE;

-- =====================================================
-- TABLE: PATIENT
-- =====================================================
CREATE TABLE PATIENT (
    id_patient INT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    date_naissance DATE NOT NULL,
    sexe CHAR(1) CHECK (sexe IN ('M', 'F', 'A')),
    adresse VARCHAR(255),
    telephone VARCHAR(20),
    email VARCHAR(100),
    numero_secu VARCHAR(15) UNIQUE NOT NULL,
    date_creation DATE DEFAULT CURRENT_DATE,
    CONSTRAINT chk_date_naissance CHECK (date_naissance <= CURRENT_DATE)
);

-- Index pour améliorer les performances
CREATE INDEX idx_patient_nom ON PATIENT(nom, prenom);
CREATE INDEX idx_patient_numero_secu ON PATIENT(numero_secu);

-- =====================================================
-- TABLE: PROFESSIONNEL
-- =====================================================
CREATE TABLE PROFESSIONNEL (
    id_professionnel INT PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    specialite VARCHAR(100) NOT NULL,
    numero_rpps VARCHAR(20) UNIQUE NOT NULL,
    telephone VARCHAR(20),
    email VARCHAR(100),
    date_embauche DATE,
    CONSTRAINT chk_date_embauche CHECK (date_embauche <= CURRENT_DATE)
);

-- Index
CREATE INDEX idx_professionnel_specialite ON PROFESSIONNEL(specialite);
CREATE INDEX idx_professionnel_nom ON PROFESSIONNEL(nom, prenom);

-- =====================================================
-- TABLE: ETABLISSEMENT
-- =====================================================
CREATE TABLE ETABLISSEMENT (
    id_etablissement INT PRIMARY KEY,
    nom VARCHAR(200) NOT NULL,
    type VARCHAR(50) CHECK (type IN ('Hôpital', 'Clinique', 'Cabinet', 'Laboratoire')),
    adresse VARCHAR(255),
    telephone VARCHAR(20),
    email VARCHAR(100),
    capacite INT CHECK (capacite > 0)
);

-- Index
CREATE INDEX idx_etablissement_type ON ETABLISSEMENT(type);
CREATE INDEX idx_etablissement_nom ON ETABLISSEMENT(nom);

-- =====================================================
-- TABLE: TYPE_SOIN
-- =====================================================
CREATE TABLE TYPE_SOIN (
    id_type_soin INT PRIMARY KEY,
    libelle VARCHAR(100) NOT NULL,
    description TEXT,
    duree_moyenne INT CHECK (duree_moyenne > 0),
    tarif DECIMAL(10,2) CHECK (tarif >= 0)
);

-- Index
CREATE INDEX idx_type_soin_libelle ON TYPE_SOIN(libelle);

-- =====================================================
-- TABLE: RENDEZ_VOUS
-- =====================================================
CREATE TABLE RENDEZ_VOUS (
    id_rendez_vous INT PRIMARY KEY,
    id_patient INT NOT NULL,
    id_professionnel INT NOT NULL,
    id_etablissement INT NOT NULL,
    id_type_soin INT NOT NULL,
    date_heure TIMESTAMP NOT NULL,
    duree INT CHECK (duree > 0),
    statut VARCHAR(20) CHECK (statut IN ('Planifié', 'Confirmé', 'Annulé', 'Terminé')),
    notes TEXT,
    date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_patient) REFERENCES PATIENT(id_patient) ON DELETE CASCADE,
    FOREIGN KEY (id_professionnel) REFERENCES PROFESSIONNEL(id_professionnel) ON DELETE RESTRICT,
    FOREIGN KEY (id_etablissement) REFERENCES ETABLISSEMENT(id_etablissement) ON DELETE RESTRICT,
    FOREIGN KEY (id_type_soin) REFERENCES TYPE_SOIN(id_type_soin) ON DELETE RESTRICT
);

-- Index pour améliorer les performances des requêtes
CREATE INDEX idx_rendez_vous_patient ON RENDEZ_VOUS(id_patient);
CREATE INDEX idx_rendez_vous_professionnel ON RENDEZ_VOUS(id_professionnel);
CREATE INDEX idx_rendez_vous_date_heure ON RENDEZ_VOUS(date_heure);
CREATE INDEX idx_rendez_vous_statut ON RENDEZ_VOUS(statut);
CREATE INDEX idx_rendez_vous_etablissement ON RENDEZ_VOUS(id_etablissement);

-- =====================================================
-- TABLE: PRESCRIPTION
-- =====================================================
CREATE TABLE PRESCRIPTION (
    id_prescription INT PRIMARY KEY,
    id_rendez_vous INT,
    id_professionnel INT NOT NULL,
    date_prescription DATE NOT NULL,
    date_validite DATE,
    statut VARCHAR(20) CHECK (statut IN ('Active', 'Expirée', 'Annulée')),
    FOREIGN KEY (id_rendez_vous) REFERENCES RENDEZ_VOUS(id_rendez_vous) ON DELETE SET NULL,
    FOREIGN KEY (id_professionnel) REFERENCES PROFESSIONNEL(id_professionnel) ON DELETE RESTRICT,
    CONSTRAINT chk_date_validite CHECK (date_validite IS NULL OR date_validite >= date_prescription)
);

-- Index
CREATE INDEX idx_prescription_rendez_vous ON PRESCRIPTION(id_rendez_vous);
CREATE INDEX idx_prescription_professionnel ON PRESCRIPTION(id_professionnel);
CREATE INDEX idx_prescription_date ON PRESCRIPTION(date_prescription);
CREATE INDEX idx_prescription_statut ON PRESCRIPTION(statut);

-- =====================================================
-- TABLE: MEDICAMENT
-- =====================================================
CREATE TABLE MEDICAMENT (
    id_medicament INT PRIMARY KEY,
    nom_commercial VARCHAR(200) NOT NULL,
    principe_actif VARCHAR(200),
    dosage VARCHAR(50),
    forme VARCHAR(50),
    code_cip VARCHAR(20) UNIQUE NOT NULL
);

-- Index
CREATE INDEX idx_medicament_nom ON MEDICAMENT(nom_commercial);
CREATE INDEX idx_medicament_code_cip ON MEDICAMENT(code_cip);

-- =====================================================
-- TABLE: PRESCRIPTION_MEDICAMENT
-- =====================================================
CREATE TABLE PRESCRIPTION_MEDICAMENT (
    id_prescription INT,
    id_medicament INT,
    quantite INT CHECK (quantite > 0),
    posologie TEXT,
    PRIMARY KEY (id_prescription, id_medicament),
    FOREIGN KEY (id_prescription) REFERENCES PRESCRIPTION(id_prescription) ON DELETE CASCADE,
    FOREIGN KEY (id_medicament) REFERENCES MEDICAMENT(id_medicament) ON DELETE RESTRICT
);

-- Index
CREATE INDEX idx_pres_med_prescription ON PRESCRIPTION_MEDICAMENT(id_prescription);
CREATE INDEX idx_pres_med_medicament ON PRESCRIPTION_MEDICAMENT(id_medicament);

-- =====================================================
-- TABLE: LABORATOIRE
-- =====================================================
CREATE TABLE LABORATOIRE (
    id_laboratoire INT PRIMARY KEY,
    nom VARCHAR(200) NOT NULL,
    adresse VARCHAR(255),
    telephone VARCHAR(20),
    type_analyses VARCHAR(255)
);

-- Index
CREATE INDEX idx_laboratoire_nom ON LABORATOIRE(nom);

-- =====================================================
-- TABLE: ANALYSE
-- =====================================================
CREATE TABLE ANALYSE (
    id_analyse INT PRIMARY KEY,
    id_prescription INT,
    id_laboratoire INT NOT NULL,
    type_analyse VARCHAR(100) NOT NULL,
    date_analyse DATE,
    resultat TEXT,
    statut VARCHAR(20) CHECK (statut IN ('En attente', 'En cours', 'Terminé')),
    FOREIGN KEY (id_prescription) REFERENCES PRESCRIPTION(id_prescription) ON DELETE SET NULL,
    FOREIGN KEY (id_laboratoire) REFERENCES LABORATOIRE(id_laboratoire) ON DELETE RESTRICT
);

-- Index
CREATE INDEX idx_analyse_prescription ON ANALYSE(id_prescription);
CREATE INDEX idx_analyse_laboratoire ON ANALYSE(id_laboratoire);
CREATE INDEX idx_analyse_date ON ANALYSE(date_analyse);
CREATE INDEX idx_analyse_statut ON ANALYSE(statut);

-- =====================================================
-- COMMENTAIRES SUR LES TABLES
-- =====================================================
COMMENT ON TABLE PATIENT IS 'Table des patients du système';
COMMENT ON TABLE PROFESSIONNEL IS 'Table des professionnels de santé';
COMMENT ON TABLE ETABLISSEMENT IS 'Table des établissements de santé';
COMMENT ON TABLE TYPE_SOIN IS 'Table des types de soins disponibles';
COMMENT ON TABLE RENDEZ_VOUS IS 'Table des rendez-vous médicaux';
COMMENT ON TABLE PRESCRIPTION IS 'Table des prescriptions médicales';
COMMENT ON TABLE MEDICAMENT IS 'Table des médicaments';
COMMENT ON TABLE PRESCRIPTION_MEDICAMENT IS 'Table de liaison entre prescriptions et médicaments';
COMMENT ON TABLE LABORATOIRE IS 'Table des laboratoires d''analyses';
COMMENT ON TABLE ANALYSE IS 'Table des analyses médicales';

