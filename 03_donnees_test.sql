-- =====================================================
-- Script d'Insertion de Données de Test
-- Système de Gestion de Santé
-- =====================================================

-- =====================================================
-- INSERTION: PATIENT
-- =====================================================
INSERT INTO PATIENT (id_patient, nom, prenom, date_naissance, sexe, adresse, telephone, email, numero_secu, date_creation) VALUES
(1, 'Dupont', 'Jean', '1985-03-15', 'M', '123 Rue de la Santé, 75001 Paris', '0612345678', 'jean.dupont@email.com', '1850315123456', '2023-01-10'),
(2, 'Martin', 'Marie', '1990-07-22', 'F', '45 Avenue des Fleurs, 69001 Lyon', '0623456789', 'marie.martin@email.com', '1900722123456', '2023-02-15'),
(3, 'Bernard', 'Pierre', '1978-11-30', 'M', '78 Boulevard Victor Hugo, 13001 Marseille', '0634567890', 'pierre.bernard@email.com', '1781130123456', '2023-01-20'),
(4, 'Dubois', 'Sophie', '1995-05-18', 'F', '12 Rue du Commerce, 33000 Bordeaux', '0645678901', 'sophie.dubois@email.com', '1950518123456', '2023-03-05'),
(5, 'Leroy', 'Thomas', '1988-09-12', 'M', '56 Place de la République, 31000 Toulouse', '0656789012', 'thomas.leroy@email.com', '1880912123456', '2023-02-28'),
(6, 'Moreau', 'Julie', '1992-12-25', 'F', '89 Rue de la Paix, 59000 Lille', '0667890123', 'julie.moreau@email.com', '1921225123456', '2023-04-10'),
(7, 'Petit', 'Lucas', '1980-04-08', 'M', '34 Avenue de la Gare, 67000 Strasbourg', '0678901234', 'lucas.petit@email.com', '1800408123456', '2023-01-15'),
(8, 'Robert', 'Emma', '1998-08-14', 'F', '67 Boulevard Saint-Michel, 75005 Paris', '0689012345', 'emma.robert@email.com', '1980814123456', '2023-05-20');

-- =====================================================
-- INSERTION: PROFESSIONNEL
-- =====================================================
INSERT INTO PROFESSIONNEL (id_professionnel, nom, prenom, specialite, numero_rpps, telephone, email, date_embauche) VALUES
(1, 'Garcia', 'Dr. Carlos', 'Cardiologie', 'RPPS001234', '0611111111', 'carlos.garcia@hospital.fr', '2020-01-15'),
(2, 'Lefebvre', 'Dr. Anne', 'Dermatologie', 'RPPS002345', '0622222222', 'anne.lefebvre@hospital.fr', '2019-03-20'),
(3, 'Simon', 'Dr. Marc', 'Pédiatrie', 'RPPS003456', '0633333333', 'marc.simon@hospital.fr', '2021-06-10'),
(4, 'Michel', 'Dr. Claire', 'Gynécologie', 'RPPS004567', '0644444444', 'claire.michel@hospital.fr', '2018-09-05'),
(5, 'Laurent', 'Dr. Paul', 'Neurologie', 'RPPS005678', '0655555555', 'paul.laurent@hospital.fr', '2020-11-12'),
(6, 'Roux', 'Dr. Isabelle', 'Ophtalmologie', 'RPPS006789', '0666666666', 'isabelle.roux@hospital.fr', '2019-02-28'),
(7, 'Fournier', 'Dr. David', 'Orthopédie', 'RPPS007890', '0677777777', 'david.fournier@hospital.fr', '2021-04-15'),
(8, 'Girard', 'Dr. Laura', 'Psychiatrie', 'RPPS008901', '0688888888', 'laura.girard@hospital.fr', '2020-07-22');

-- =====================================================
-- INSERTION: ETABLISSEMENT
-- =====================================================
INSERT INTO ETABLISSEMENT (id_etablissement, nom, type, adresse, telephone, email, capacite) VALUES
(1, 'Hôpital Central de Paris', 'Hôpital', '1 Avenue de la Santé, 75014 Paris', '0145678901', 'contact@hospital-paris.fr', 500),
(2, 'Clinique Saint-Martin', 'Clinique', '25 Rue Saint-Martin, 69002 Lyon', '0478901234', 'contact@clinique-lyon.fr', 150),
(3, 'Cabinet Médical du Centre', 'Cabinet', '10 Place du Marché, 13001 Marseille', '0491234567', 'contact@cabinet-marseille.fr', 20),
(4, 'Laboratoire BioAnalyses', 'Laboratoire', '5 Boulevard de la Science, 33000 Bordeaux', '0556789012', 'contact@lab-bordeaux.fr', 50),
(5, 'Hôpital Régional de Toulouse', 'Hôpital', '100 Avenue des Pyrénées, 31000 Toulouse', '0561234567', 'contact@hospital-toulouse.fr', 300),
(6, 'Clinique Santé Plus', 'Clinique', '50 Rue de la Santé, 59000 Lille', '0323456789', 'contact@clinique-lille.fr', 100),
(7, 'Laboratoire Médical Strasbourg', 'Laboratoire', '15 Rue de la Médecine, 67000 Strasbourg', '0389012345', 'contact@lab-strasbourg.fr', 30);

-- =====================================================
-- INSERTION: TYPE_SOIN
-- =====================================================
INSERT INTO TYPE_SOIN (id_type_soin, libelle, description, duree_moyenne, tarif) VALUES
(1, 'Consultation générale', 'Consultation médicale générale', 30, 25.00),
(2, 'Consultation spécialisée', 'Consultation avec un spécialiste', 45, 50.00),
(3, 'Examen cardiologique', 'Examen complet du cœur', 60, 120.00),
(4, 'Examen dermatologique', 'Examen de la peau', 30, 60.00),
(5, 'Consultation pédiatrique', 'Consultation pour enfants', 30, 30.00),
(6, 'Examen gynécologique', 'Examen gynécologique complet', 45, 80.00),
(7, 'Examen neurologique', 'Examen du système nerveux', 60, 150.00),
(8, 'Examen ophtalmologique', 'Examen de la vue', 45, 70.00),
(9, 'Consultation orthopédique', 'Examen des os et articulations', 45, 90.00),
(10, 'Consultation psychiatrique', 'Consultation psychiatrique', 60, 100.00);

-- =====================================================
-- INSERTION: RENDEZ_VOUS
-- =====================================================
INSERT INTO RENDEZ_VOUS (id_rendez_vous, id_patient, id_professionnel, id_etablissement, id_type_soin, date_heure, duree, statut, notes, date_creation) VALUES
(1, 1, 1, 1, 3, '2024-01-15 09:00:00', 60, 'Terminé', 'Examen de routine', '2023-12-20 10:00:00'),
(2, 2, 2, 2, 4, '2024-01-20 10:30:00', 30, 'Terminé', 'Contrôle annuel', '2023-12-25 11:00:00'),
(3, 3, 3, 3, 5, '2024-02-01 14:00:00', 30, 'Terminé', 'Vaccination', '2024-01-05 09:00:00'),
(4, 4, 4, 2, 6, '2024-02-10 11:00:00', 45, 'Terminé', 'Suivi de grossesse', '2024-01-15 10:00:00'),
(5, 5, 5, 5, 7, '2024-02-15 15:30:00', 60, 'Terminé', 'Consultation pour migraines', '2024-01-20 14:00:00'),
(6, 6, 6, 2, 8, '2024-03-01 09:00:00', 45, 'Terminé', 'Examen de la vue', '2024-02-10 08:00:00'),
(7, 7, 7, 1, 9, '2024-03-10 10:00:00', 45, 'Terminé', 'Douleur au genou', '2024-02-15 09:00:00'),
(8, 8, 8, 1, 10, '2024-03-20 14:00:00', 60, 'Terminé', 'Suivi psychiatrique', '2024-02-25 13:00:00'),
(9, 1, 1, 1, 3, '2024-04-15 09:00:00', 60, 'Confirmé', 'Contrôle de suivi', '2024-03-20 10:00:00'),
(10, 2, 2, 2, 4, '2024-04-20 10:30:00', 30, 'Planifié', 'Nouveau problème de peau', '2024-03-25 11:00:00'),
(11, 3, 3, 3, 5, '2024-05-01 14:00:00', 30, 'Planifié', 'Consultation de routine', '2024-04-05 09:00:00'),
(12, 4, 4, 2, 6, '2024-05-10 11:00:00', 45, 'Planifié', 'Contrôle post-natal', '2024-04-15 10:00:00'),
(13, 5, 5, 5, 7, '2024-05-15 15:30:00', 60, 'Planifié', 'Suivi neurologique', '2024-04-20 14:00:00'),
(14, 1, 2, 1, 4, '2024-01-10 11:00:00', 30, 'Annulé', 'Patient a annulé', '2023-12-15 10:00:00');

-- =====================================================
-- INSERTION: PRESCRIPTION
-- =====================================================
INSERT INTO PRESCRIPTION (id_prescription, id_rendez_vous, id_professionnel, date_prescription, date_validite, statut) VALUES
(1, 1, 1, '2024-01-15', '2024-04-15', 'Active'),
(2, 2, 2, '2024-01-20', '2024-04-20', 'Active'),
(3, 3, 3, '2024-02-01', '2024-05-01', 'Active'),
(4, 4, 4, '2024-02-10', '2024-05-10', 'Active'),
(5, 5, 5, '2024-02-15', '2024-05-15', 'Active'),
(6, 6, 6, '2024-03-01', '2024-06-01', 'Active'),
(7, 7, 7, '2024-03-10', '2024-06-10', 'Active'),
(8, 8, 8, '2024-03-20', '2024-06-20', 'Active'),
(9, 1, 1, '2023-12-15', '2024-01-15', 'Expirée'),
(10, 2, 2, '2023-11-20', '2024-01-20', 'Expirée');

-- =====================================================
-- INSERTION: MEDICAMENT
-- =====================================================
INSERT INTO MEDICAMENT (id_medicament, nom_commercial, principe_actif, dosage, forme, code_cip) VALUES
(1, 'Aspirine 500mg', 'Acide acétylsalicylique', '500mg', 'Comprimé', 'CIP34009312345678'),
(2, 'Paracétamol 1000mg', 'Paracétamol', '1000mg', 'Comprimé', 'CIP34009312345679'),
(3, 'Ibuprofène 400mg', 'Ibuprofène', '400mg', 'Comprimé', 'CIP34009312345680'),
(4, 'Amoxicilline 1g', 'Amoxicilline', '1g', 'Comprimé', 'CIP34009312345681'),
(5, 'Ventoline', 'Salbutamol', '100µg', 'Aérosol', 'CIP34009312345682'),
(6, 'Doliprane 500mg', 'Paracétamol', '500mg', 'Comprimé', 'CIP34009312345683'),
(7, 'Spasfon', 'Phloroglucinol', '80mg', 'Comprimé', 'CIP34009312345684'),
(8, 'Dafalgan 1000mg', 'Paracétamol', '1000mg', 'Comprimé', 'CIP34009312345685'),
(9, 'Augmentin 1g', 'Amoxicilline + Acide clavulanique', '1g', 'Comprimé', 'CIP34009312345686'),
(10, 'Cortisone 20mg', 'Prednisone', '20mg', 'Comprimé', 'CIP34009312345687');

-- =====================================================
-- INSERTION: PRESCRIPTION_MEDICAMENT
-- =====================================================
INSERT INTO PRESCRIPTION_MEDICAMENT (id_prescription, id_medicament, quantite, posologie) VALUES
(1, 1, 30, '1 comprimé matin et soir pendant 15 jours'),
(1, 2, 20, '1 comprimé en cas de douleur, maximum 3 par jour'),
(2, 3, 20, '1 comprimé 3 fois par jour pendant 7 jours'),
(3, 4, 14, '1 comprimé matin et soir pendant 7 jours'),
(4, 5, 1, '2 bouffées en cas de besoin, maximum 4 fois par jour'),
(5, 6, 30, '1 comprimé toutes les 6 heures en cas de douleur'),
(6, 7, 20, '2 comprimés 3 fois par jour'),
(7, 8, 20, '1 comprimé matin et soir'),
(8, 9, 14, '1 comprimé matin et soir pendant 7 jours'),
(8, 10, 20, '1 comprimé le matin, diminuer progressivement');

-- =====================================================
-- INSERTION: LABORATOIRE
-- =====================================================
INSERT INTO LABORATOIRE (id_laboratoire, nom, adresse, telephone, type_analyses) VALUES
(1, 'Laboratoire BioAnalyses', '5 Boulevard de la Science, 33000 Bordeaux', '0556789012', 'Biologie, Hématologie, Biochimie'),
(2, 'Laboratoire Médical Strasbourg', '15 Rue de la Médecine, 67000 Strasbourg', '0389012345', 'Biologie, Microbiologie, Sérologie'),
(3, 'Labo Santé Paris', '20 Avenue de la Recherche, 75013 Paris', '0145678902', 'Biologie, Génétique, Immunologie'),
(4, 'Analyses Médicales Lyon', '30 Rue de la Science, 69003 Lyon', '0478901235', 'Biologie, Hormonologie, Toxicologie');

-- =====================================================
-- INSERTION: ANALYSE
-- =====================================================
INSERT INTO ANALYSE (id_analyse, id_prescription, id_laboratoire, type_analyse, date_analyse, resultat, statut) VALUES
(1, 1, 1, 'Bilan sanguin complet', '2024-01-16', 'Taux normal, cholestérol légèrement élevé', 'Terminé'),
(2, 2, 2, 'Biopsie cutanée', '2024-01-21', 'Bénin, surveillance recommandée', 'Terminé'),
(3, 3, 3, 'Test allergique', '2024-02-02', 'Aucune allergie détectée', 'Terminé'),
(4, 4, 1, 'Bilan hormonal', '2024-02-11', 'Taux normaux', 'Terminé'),
(5, 5, 2, 'IRM cérébrale', '2024-02-16', 'Aucune anomalie détectée', 'Terminé'),
(6, 6, 3, 'Examen de la vue approfondi', '2024-03-02', 'Vision normale, légère myopie', 'Terminé'),
(7, 7, 1, 'Radiographie genou', '2024-03-11', 'Légère arthrose, traitement recommandé', 'Terminé'),
(8, 8, 2, 'Bilan psychologique', '2024-03-21', 'Amélioration constatée, suivi à maintenir', 'Terminé'),
(9, 1, 1, 'Contrôle cholestérol', '2024-04-20', NULL, 'En attente'),
(10, 2, 2, 'Suivi dermatologique', '2024-05-01', NULL, 'En attente');

-- =====================================================
-- Vérification des données insérées
-- =====================================================
SELECT 'PATIENT' as Table_Name, COUNT(*) as Nombre_Enregistrements FROM PATIENT
UNION ALL
SELECT 'PROFESSIONNEL', COUNT(*) FROM PROFESSIONNEL
UNION ALL
SELECT 'ETABLISSEMENT', COUNT(*) FROM ETABLISSEMENT
UNION ALL
SELECT 'TYPE_SOIN', COUNT(*) FROM TYPE_SOIN
UNION ALL
SELECT 'RENDEZ_VOUS', COUNT(*) FROM RENDEZ_VOUS
UNION ALL
SELECT 'PRESCRIPTION', COUNT(*) FROM PRESCRIPTION
UNION ALL
SELECT 'MEDICAMENT', COUNT(*) FROM MEDICAMENT
UNION ALL
SELECT 'PRESCRIPTION_MEDICAMENT', COUNT(*) FROM PRESCRIPTION_MEDICAMENT
UNION ALL
SELECT 'LABORATOIRE', COUNT(*) FROM LABORATOIRE
UNION ALL
SELECT 'ANALYSE', COUNT(*) FROM ANALYSE;

