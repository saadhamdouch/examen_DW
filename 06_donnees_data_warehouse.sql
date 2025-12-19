-- =====================================================
-- Script d'Insertion de Données dans le Data Warehouse
-- Système de Gestion de Santé
-- =====================================================

-- =====================================================
-- INSERTION: D_TEMPS (Génération pour 2024)
-- =====================================================
-- Note: En production, utiliser une procédure pour générer automatiquement
INSERT INTO D_TEMPS (id_temps, date_complete, jour, mois, trimestre, semestre, annee, jour_semaine, numero_jour_semaine, est_weekend, est_ferie, libelle_mois, libelle_trimestre, libelle_semestre) VALUES
(20240101, '2024-01-01', 1, 1, 1, 1, 2024, 'Lundi', 1, FALSE, TRUE, 'Janvier', 'T1', 'S1'),
(20240115, '2024-01-15', 15, 1, 1, 1, 2024, 'Lundi', 1, FALSE, FALSE, 'Janvier', 'T1', 'S1'),
(20240120, '2024-01-20', 20, 1, 1, 1, 2024, 'Samedi', 6, TRUE, FALSE, 'Janvier', 'T1', 'S1'),
(20240201, '2024-02-01', 1, 2, 1, 1, 2024, 'Jeudi', 4, FALSE, FALSE, 'Février', 'T1', 'S1'),
(20240210, '2024-02-10', 10, 2, 1, 1, 2024, 'Samedi', 6, TRUE, FALSE, 'Février', 'T1', 'S1'),
(20240215, '2024-02-15', 15, 2, 1, 1, 2024, 'Jeudi', 4, FALSE, FALSE, 'Février', 'T1', 'S1'),
(20240301, '2024-03-01', 1, 3, 1, 1, 2024, 'Vendredi', 5, FALSE, FALSE, 'Mars', 'T1', 'S1'),
(20240310, '2024-03-10', 10, 3, 1, 1, 2024, 'Dimanche', 7, TRUE, FALSE, 'Mars', 'T1', 'S1'),
(20240320, '2024-03-20', 20, 3, 1, 1, 2024, 'Mercredi', 3, FALSE, FALSE, 'Mars', 'T1', 'S1'),
(20240415, '2024-04-15', 15, 4, 2, 1, 2024, 'Lundi', 1, FALSE, FALSE, 'Avril', 'T2', 'S1'),
(20240420, '2024-04-20', 20, 4, 2, 1, 2024, 'Samedi', 6, TRUE, FALSE, 'Avril', 'T2', 'S1'),
(20240501, '2024-05-01', 1, 5, 2, 1, 2024, 'Mercredi', 3, FALSE, TRUE, 'Mai', 'T2', 'S1'),
(20240510, '2024-05-10', 10, 5, 2, 1, 2024, 'Vendredi', 5, FALSE, FALSE, 'Mai', 'T2', 'S1'),
(20240515, '2024-05-15', 15, 5, 2, 1, 2024, 'Mercredi', 3, FALSE, FALSE, 'Mai', 'T2', 'S1');

-- =====================================================
-- INSERTION: D_GEOGRAPHIE
-- =====================================================
INSERT INTO D_GEOGRAPHIE (id_geographie, ville, departement, region, code_postal, pays) VALUES
(1, 'Paris', '75', 'Île-de-France', '75001', 'France'),
(2, 'Lyon', '69', 'Auvergne-Rhône-Alpes', '69001', 'France'),
(3, 'Marseille', '13', 'Provence-Alpes-Côte d''Azur', '13001', 'France'),
(4, 'Bordeaux', '33', 'Nouvelle-Aquitaine', '33000', 'France'),
(5, 'Toulouse', '31', 'Occitanie', '31000', 'France'),
(6, 'Lille', '59', 'Hauts-de-France', '59000', 'France'),
(7, 'Strasbourg', '67', 'Grand Est', '67000', 'France');

-- =====================================================
-- INSERTION: D_PATIENT
-- =====================================================
INSERT INTO D_PATIENT (id_patient_dw, id_patient_source, nom, prenom, age, tranche_age, sexe, ville, departement, region, date_creation) VALUES
(1, 1, 'Dupont', 'Jean', 39, '31-50', 'M', 'Paris', '75', 'Île-de-France', '2023-01-10'),
(2, 2, 'Martin', 'Marie', 34, '31-50', 'F', 'Lyon', '69', 'Auvergne-Rhône-Alpes', '2023-02-15'),
(3, 3, 'Bernard', 'Pierre', 46, '31-50', 'M', 'Marseille', '13', 'Provence-Alpes-Côte d''Azur', '2023-01-20'),
(4, 4, 'Dubois', 'Sophie', 29, '19-30', 'F', 'Bordeaux', '33', 'Nouvelle-Aquitaine', '2023-03-05'),
(5, 5, 'Leroy', 'Thomas', 36, '31-50', 'M', 'Toulouse', '31', 'Occitanie', '2023-02-28'),
(6, 6, 'Moreau', 'Julie', 32, '31-50', 'F', 'Lille', '59', 'Hauts-de-France', '2023-04-10'),
(7, 7, 'Petit', 'Lucas', 44, '31-50', 'M', 'Strasbourg', '67', 'Grand Est', '2023-01-15'),
(8, 8, 'Robert', 'Emma', 26, '19-30', 'F', 'Paris', '75', 'Île-de-France', '2023-05-20');

-- =====================================================
-- INSERTION: D_PROFESSIONNEL
-- =====================================================
INSERT INTO D_PROFESSIONNEL (id_professionnel_dw, id_professionnel_source, nom, prenom, specialite, anciennete_annees, tranche_anciennete, date_embauche, type_etablissement) VALUES
(1, 1, 'Garcia', 'Dr. Carlos', 'Cardiologie', 4, '0-5', '2020-01-15', 'Hôpital'),
(2, 2, 'Lefebvre', 'Dr. Anne', 'Dermatologie', 5, '0-5', '2019-03-20', 'Clinique'),
(3, 3, 'Simon', 'Dr. Marc', 'Pédiatrie', 3, '0-5', '2021-06-10', 'Cabinet'),
(4, 4, 'Michel', 'Dr. Claire', 'Gynécologie', 6, '6-10', '2018-09-05', 'Clinique'),
(5, 5, 'Laurent', 'Dr. Paul', 'Neurologie', 4, '0-5', '2020-11-12', 'Hôpital'),
(6, 6, 'Roux', 'Dr. Isabelle', 'Ophtalmologie', 5, '0-5', '2019-02-28', 'Clinique'),
(7, 7, 'Fournier', 'Dr. David', 'Orthopédie', 3, '0-5', '2021-04-15', 'Hôpital'),
(8, 8, 'Girard', 'Dr. Laura', 'Psychiatrie', 4, '0-5', '2020-07-22', 'Hôpital');

-- =====================================================
-- INSERTION: D_ETABLISSEMENT
-- =====================================================
INSERT INTO D_ETABLISSEMENT (id_etablissement_dw, id_etablissement_source, nom, type, ville, departement, region, capacite, taille_categorie, code_postal) VALUES
(1, 1, 'Hôpital Central de Paris', 'Hôpital', 'Paris', '75', 'Île-de-France', 500, 'Grand', '75014'),
(2, 2, 'Clinique Saint-Martin', 'Clinique', 'Lyon', '69', 'Auvergne-Rhône-Alpes', 150, 'Moyen', '69002'),
(3, 3, 'Cabinet Médical du Centre', 'Cabinet', 'Marseille', '13', 'Provence-Alpes-Côte d''Azur', 20, 'Petit', '13001'),
(4, 4, 'Laboratoire BioAnalyses', 'Laboratoire', 'Bordeaux', '33', 'Nouvelle-Aquitaine', 50, 'Petit', '33000'),
(5, 5, 'Hôpital Régional de Toulouse', 'Hôpital', 'Toulouse', '31', 'Occitanie', 300, 'Grand', '31000'),
(6, 6, 'Clinique Santé Plus', 'Clinique', 'Lille', '59', 'Hauts-de-France', 100, 'Moyen', '59000'),
(7, 7, 'Laboratoire Médical Strasbourg', 'Laboratoire', 'Strasbourg', '67', 'Grand Est', 30, 'Petit', '67000');

-- =====================================================
-- INSERTION: D_TYPE_SOIN
-- =====================================================
INSERT INTO D_TYPE_SOIN (id_type_soin_dw, id_type_soin_source, libelle, categorie, duree_moyenne, tarif, tranche_tarif) VALUES
(1, 1, 'Consultation générale', 'Consultation', 30, 25.00, '0-30'),
(2, 2, 'Consultation spécialisée', 'Consultation', 45, 50.00, '31-60'),
(3, 3, 'Examen cardiologique', 'Examen', 60, 120.00, '100+'),
(4, 4, 'Examen dermatologique', 'Examen', 30, 60.00, '61-100'),
(5, 5, 'Consultation pédiatrique', 'Consultation', 30, 30.00, '31-60'),
(6, 6, 'Examen gynécologique', 'Examen', 45, 80.00, '61-100'),
(7, 7, 'Examen neurologique', 'Examen', 60, 150.00, '100+'),
(8, 8, 'Examen ophtalmologique', 'Examen', 45, 70.00, '61-100'),
(9, 9, 'Consultation orthopédique', 'Consultation', 45, 90.00, '61-100'),
(10, 10, 'Consultation psychiatrique', 'Consultation', 60, 100.00, '100+');

-- =====================================================
-- INSERTION: F_RENDEZ_VOUS
-- =====================================================
INSERT INTO F_RENDEZ_VOUS (id_fait, id_temps, id_patient_dw, id_professionnel_dw, id_etablissement_dw, id_type_soin_dw, id_geographie, nb_rendez_vous, duree_minutes, revenus, est_annule, est_termine) VALUES
(1, 20240115, 1, 1, 1, 3, 1, 1, 60, 120.00, FALSE, TRUE),
(2, 20240120, 2, 2, 2, 4, 2, 1, 30, 60.00, FALSE, TRUE),
(3, 20240201, 3, 3, 3, 5, 3, 1, 30, 30.00, FALSE, TRUE),
(4, 20240210, 4, 4, 2, 6, 2, 1, 45, 80.00, FALSE, TRUE),
(5, 20240215, 5, 5, 5, 7, 5, 1, 60, 150.00, FALSE, TRUE),
(6, 20240301, 6, 6, 2, 8, 2, 1, 45, 70.00, FALSE, TRUE),
(7, 20240310, 7, 7, 1, 9, 1, 1, 45, 90.00, FALSE, TRUE),
(8, 20240320, 8, 8, 1, 10, 1, 1, 60, 100.00, FALSE, TRUE),
(9, 20240415, 1, 1, 1, 3, 1, 1, 60, 120.00, FALSE, FALSE),
(10, 20240420, 2, 2, 2, 4, 2, 1, 30, 60.00, FALSE, FALSE),
(11, 20240501, 3, 3, 3, 5, 3, 1, 30, 30.00, FALSE, FALSE),
(12, 20240510, 4, 4, 2, 6, 2, 1, 45, 80.00, FALSE, FALSE),
(13, 20240515, 5, 5, 5, 7, 5, 1, 60, 150.00, FALSE, FALSE),
(14, 20240110, 1, 2, 1, 4, 1, 1, 30, 60.00, TRUE, FALSE);

-- =====================================================
-- INSERTION: F_PRESCRIPTION
-- =====================================================
INSERT INTO F_PRESCRIPTION (id_fait, id_temps, id_patient_dw, id_professionnel_dw, id_etablissement_dw, nb_prescriptions, nb_medicaments, cout_total, statut) VALUES
(1, 20240115, 1, 1, 1, 1, 2, 45.00, 'Active'),
(2, 20240120, 2, 2, 2, 1, 1, 15.00, 'Active'),
(3, 20240201, 3, 3, 3, 1, 1, 25.00, 'Active'),
(4, 20240210, 4, 4, 2, 1, 1, 30.00, 'Active'),
(5, 20240215, 5, 5, 5, 1, 1, 20.00, 'Active'),
(6, 20240301, 6, 6, 2, 1, 1, 18.00, 'Active'),
(7, 20240310, 7, 7, 1, 1, 1, 22.00, 'Active'),
(8, 20240320, 8, 8, 1, 1, 2, 50.00, 'Active');

-- =====================================================
-- Vérification des données insérées
-- =====================================================
SELECT 'D_TEMPS' as Table_Name, COUNT(*) as Nombre_Enregistrements FROM D_TEMPS
UNION ALL
SELECT 'D_GEOGRAPHIE', COUNT(*) FROM D_GEOGRAPHIE
UNION ALL
SELECT 'D_PATIENT', COUNT(*) FROM D_PATIENT
UNION ALL
SELECT 'D_PROFESSIONNEL', COUNT(*) FROM D_PROFESSIONNEL
UNION ALL
SELECT 'D_ETABLISSEMENT', COUNT(*) FROM D_ETABLISSEMENT
UNION ALL
SELECT 'D_TYPE_SOIN', COUNT(*) FROM D_TYPE_SOIN
UNION ALL
SELECT 'F_RENDEZ_VOUS', COUNT(*) FROM F_RENDEZ_VOUS
UNION ALL
SELECT 'F_PRESCRIPTION', COUNT(*) FROM F_PRESCRIPTION;

