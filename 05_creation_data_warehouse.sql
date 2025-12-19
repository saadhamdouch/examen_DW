-- =====================================================
-- Script de Création du Data Warehouse
-- Système de Gestion de Santé - Modèle en Étoile
-- =====================================================

-- Suppression des tables si elles existent
DROP TABLE IF EXISTS F_RENDEZ_VOUS CASCADE;
DROP TABLE IF EXISTS F_PRESCRIPTION CASCADE;
DROP TABLE IF EXISTS D_TEMPS CASCADE;
DROP TABLE IF EXISTS D_PATIENT CASCADE;
DROP TABLE IF EXISTS D_PROFESSIONNEL CASCADE;
DROP TABLE IF EXISTS D_ETABLISSEMENT CASCADE;
DROP TABLE IF EXISTS D_TYPE_SOIN CASCADE;
DROP TABLE IF EXISTS D_GEOGRAPHIE CASCADE;

-- =====================================================
-- DIMENSION: D_TEMPS
-- =====================================================
CREATE TABLE D_TEMPS (
    id_temps INT PRIMARY KEY,
    date_complete DATE NOT NULL UNIQUE,
    jour INT NOT NULL CHECK (jour BETWEEN 1 AND 31),
    mois INT NOT NULL CHECK (mois BETWEEN 1 AND 12),
    trimestre INT NOT NULL CHECK (trimestre BETWEEN 1 AND 4),
    semestre INT NOT NULL CHECK (semestre BETWEEN 1 AND 2),
    annee INT NOT NULL CHECK (annee > 2000),
    jour_semaine VARCHAR(20) NOT NULL,
    numero_jour_semaine INT CHECK (numero_jour_semaine BETWEEN 1 AND 7),
    est_weekend BOOLEAN DEFAULT FALSE,
    est_ferie BOOLEAN DEFAULT FALSE,
    libelle_mois VARCHAR(20),
    libelle_trimestre VARCHAR(20),
    libelle_semestre VARCHAR(20)
);

-- Index
CREATE INDEX idx_temps_date ON D_TEMPS(date_complete);
CREATE INDEX idx_temps_annee_mois ON D_TEMPS(annee, mois);
CREATE INDEX idx_temps_trimestre ON D_TEMPS(annee, trimestre);

-- =====================================================
-- DIMENSION: D_GEOGRAPHIE
-- =====================================================
CREATE TABLE D_GEOGRAPHIE (
    id_geographie INT PRIMARY KEY,
    ville VARCHAR(100) NOT NULL,
    departement VARCHAR(10),
    region VARCHAR(100),
    code_postal VARCHAR(10),
    pays VARCHAR(50) DEFAULT 'France'
);

-- Index
CREATE INDEX idx_geo_ville ON D_GEOGRAPHIE(ville);
CREATE INDEX idx_geo_departement ON D_GEOGRAPHIE(departement);
CREATE INDEX idx_geo_region ON D_GEOGRAPHIE(region);

-- =====================================================
-- DIMENSION: D_PATIENT
-- =====================================================
CREATE TABLE D_PATIENT (
    id_patient_dw INT PRIMARY KEY,
    id_patient_source INT NOT NULL, -- Clé de la BD opérationnelle
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    age INT,
    tranche_age VARCHAR(20), -- Ex: '0-18', '19-30', '31-50', '51-70', '70+'
    sexe CHAR(1) CHECK (sexe IN ('M', 'F', 'A')),
    ville VARCHAR(100),
    departement VARCHAR(10),
    region VARCHAR(100),
    date_creation DATE
);

-- Index
CREATE INDEX idx_patient_source ON D_PATIENT(id_patient_source);
CREATE INDEX idx_patient_tranche_age ON D_PATIENT(tranche_age);
CREATE INDEX idx_patient_region ON D_PATIENT(region);

-- =====================================================
-- DIMENSION: D_PROFESSIONNEL
-- =====================================================
CREATE TABLE D_PROFESSIONNEL (
    id_professionnel_dw INT PRIMARY KEY,
    id_professionnel_source INT NOT NULL, -- Clé de la BD opérationnelle
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    specialite VARCHAR(100) NOT NULL,
    anciennete_annees INT, -- Nombre d'années d'ancienneté
    tranche_anciennete VARCHAR(20), -- Ex: '0-5', '6-10', '11-20', '20+'
    date_embauche DATE,
    type_etablissement VARCHAR(50) -- Type d'établissement principal
);

-- Index
CREATE INDEX idx_prof_source ON D_PROFESSIONNEL(id_professionnel_source);
CREATE INDEX idx_prof_specialite ON D_PROFESSIONNEL(specialite);
CREATE INDEX idx_prof_anciennete ON D_PROFESSIONNEL(tranche_anciennete);

-- =====================================================
-- DIMENSION: D_ETABLISSEMENT
-- =====================================================
CREATE TABLE D_ETABLISSEMENT (
    id_etablissement_dw INT PRIMARY KEY,
    id_etablissement_source INT NOT NULL, -- Clé de la BD opérationnelle
    nom VARCHAR(200) NOT NULL,
    type VARCHAR(50) CHECK (type IN ('Hôpital', 'Clinique', 'Cabinet', 'Laboratoire')),
    ville VARCHAR(100),
    departement VARCHAR(10),
    region VARCHAR(100),
    capacite INT CHECK (capacite > 0),
    taille_categorie VARCHAR(20), -- Ex: 'Petit', 'Moyen', 'Grand'
    code_postal VARCHAR(10)
);

-- Index
CREATE INDEX idx_etab_source ON D_ETABLISSEMENT(id_etablissement_source);
CREATE INDEX idx_etab_type ON D_ETABLISSEMENT(type);
CREATE INDEX idx_etab_region ON D_ETABLISSEMENT(region);
CREATE INDEX idx_etab_taille ON D_ETABLISSEMENT(taille_categorie);

-- =====================================================
-- DIMENSION: D_TYPE_SOIN
-- =====================================================
CREATE TABLE D_TYPE_SOIN (
    id_type_soin_dw INT PRIMARY KEY,
    id_type_soin_source INT NOT NULL, -- Clé de la BD opérationnelle
    libelle VARCHAR(100) NOT NULL,
    categorie VARCHAR(50), -- Ex: 'Consultation', 'Examen', 'Urgence'
    duree_moyenne INT CHECK (duree_moyenne > 0),
    tarif DECIMAL(10,2) CHECK (tarif >= 0),
    tranche_tarif VARCHAR(20) -- Ex: '0-30', '31-60', '61-100', '100+'
);

-- Index
CREATE INDEX idx_type_soin_source ON D_TYPE_SOIN(id_type_soin_source);
CREATE INDEX idx_type_soin_categorie ON D_TYPE_SOIN(categorie);
CREATE INDEX idx_type_soin_tranche ON D_TYPE_SOIN(tranche_tarif);

-- =====================================================
-- TABLE DE FAIT: F_RENDEZ_VOUS
-- =====================================================
CREATE TABLE F_RENDEZ_VOUS (
    id_fait INT PRIMARY KEY,
    id_temps INT NOT NULL,
    id_patient_dw INT NOT NULL,
    id_professionnel_dw INT NOT NULL,
    id_etablissement_dw INT NOT NULL,
    id_type_soin_dw INT NOT NULL,
    id_geographie INT,
    -- Mesures
    nb_rendez_vous INT DEFAULT 1,
    duree_minutes INT,
    revenus DECIMAL(10,2),
    est_annule BOOLEAN DEFAULT FALSE,
    est_termine BOOLEAN DEFAULT FALSE,
    -- Clés étrangères
    FOREIGN KEY (id_temps) REFERENCES D_TEMPS(id_temps) ON DELETE RESTRICT,
    FOREIGN KEY (id_patient_dw) REFERENCES D_PATIENT(id_patient_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_professionnel_dw) REFERENCES D_PROFESSIONNEL(id_professionnel_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_etablissement_dw) REFERENCES D_ETABLISSEMENT(id_etablissement_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_type_soin_dw) REFERENCES D_TYPE_SOIN(id_type_soin_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_geographie) REFERENCES D_GEOGRAPHIE(id_geographie) ON DELETE RESTRICT
);

-- Index pour améliorer les performances des requêtes analytiques
CREATE INDEX idx_fait_temps ON F_RENDEZ_VOUS(id_temps);
CREATE INDEX idx_fait_patient ON F_RENDEZ_VOUS(id_patient_dw);
CREATE INDEX idx_fait_professionnel ON F_RENDEZ_VOUS(id_professionnel_dw);
CREATE INDEX idx_fait_etablissement ON F_RENDEZ_VOUS(id_etablissement_dw);
CREATE INDEX idx_fait_type_soin ON F_RENDEZ_VOUS(id_type_soin_dw);
CREATE INDEX idx_fait_geographie ON F_RENDEZ_VOUS(id_geographie);
CREATE INDEX idx_fait_statut ON F_RENDEZ_VOUS(est_annule, est_termine);

-- =====================================================
-- TABLE DE FAIT: F_PRESCRIPTION (Optionnel)
-- =====================================================
CREATE TABLE F_PRESCRIPTION (
    id_fait INT PRIMARY KEY,
    id_temps INT NOT NULL,
    id_patient_dw INT NOT NULL,
    id_professionnel_dw INT NOT NULL,
    id_etablissement_dw INT,
    -- Mesures
    nb_prescriptions INT DEFAULT 1,
    nb_medicaments INT,
    cout_total DECIMAL(10,2),
    statut VARCHAR(20),
    -- Clés étrangères
    FOREIGN KEY (id_temps) REFERENCES D_TEMPS(id_temps) ON DELETE RESTRICT,
    FOREIGN KEY (id_patient_dw) REFERENCES D_PATIENT(id_patient_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_professionnel_dw) REFERENCES D_PROFESSIONNEL(id_professionnel_dw) ON DELETE RESTRICT,
    FOREIGN KEY (id_etablissement_dw) REFERENCES D_ETABLISSEMENT(id_etablissement_dw) ON DELETE SET NULL
);

-- Index
CREATE INDEX idx_fait_pres_temps ON F_PRESCRIPTION(id_temps);
CREATE INDEX idx_fait_pres_patient ON F_PRESCRIPTION(id_patient_dw);
CREATE INDEX idx_fait_pres_professionnel ON F_PRESCRIPTION(id_professionnel_dw);

-- =====================================================
-- COMMENTAIRES
-- =====================================================
COMMENT ON TABLE D_TEMPS IS 'Dimension temporelle pour l''analyse des données';
COMMENT ON TABLE D_PATIENT IS 'Dimension patient avec attributs dérivés';
COMMENT ON TABLE D_PROFESSIONNEL IS 'Dimension professionnel de santé';
COMMENT ON TABLE D_ETABLISSEMENT IS 'Dimension établissement de santé';
COMMENT ON TABLE D_TYPE_SOIN IS 'Dimension type de soin';
COMMENT ON TABLE D_GEOGRAPHIE IS 'Dimension géographique';
COMMENT ON TABLE F_RENDEZ_VOUS IS 'Table de fait principale pour l''analyse des rendez-vous';
COMMENT ON TABLE F_PRESCRIPTION IS 'Table de fait pour l''analyse des prescriptions';

