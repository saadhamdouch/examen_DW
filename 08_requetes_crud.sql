-- =====================================================
-- Requêtes CRUD (Create, Read, Update, Delete)
-- Système de Gestion de Santé
-- =====================================================

-- =====================================================
-- CREATE - Opérations d'insertion
-- =====================================================

-- 1. Créer un nouveau patient
INSERT INTO PATIENT (id_patient, nom, prenom, date_naissance, sexe, adresse, telephone, email, numero_secu, date_creation)
VALUES (9, 'Durand', 'Alice', '1993-06-15', 'F', '123 Rue Example, 75001 Paris', '0698765432', 'alice.durand@email.com', '1930615123456', CURRENT_DATE);

-- 2. Créer un nouveau professionnel
INSERT INTO PROFESSIONNEL (id_professionnel, nom, prenom, specialite, numero_rpps, telephone, email, date_embauche)
VALUES (9, 'Blanc', 'Dr. Sophie', 'Endocrinologie', 'RPPS009012', '0699999999', 'sophie.blanc@hospital.fr', '2022-01-10');

-- 3. Créer un nouveau rendez-vous
INSERT INTO RENDEZ_VOUS (id_rendez_vous, id_patient, id_professionnel, id_etablissement, id_type_soin, date_heure, duree, statut, notes)
VALUES (15, 9, 9, 1, 2, '2024-06-01 10:00:00', 45, 'Planifié', 'Première consultation');

-- 4. Créer une nouvelle prescription
INSERT INTO PRESCRIPTION (id_prescription, id_rendez_vous, id_professionnel, date_prescription, date_validite, statut)
VALUES (11, 15, 9, CURRENT_DATE, CURRENT_DATE + INTERVAL '3 months', 'Active');

-- 5. Ajouter un médicament à une prescription
INSERT INTO PRESCRIPTION_MEDICAMENT (id_prescription, id_medicament, quantite, posologie)
VALUES (11, 2, 20, '1 comprimé matin et soir pendant 10 jours');

-- =====================================================
-- READ - Opérations de lecture
-- =====================================================

-- 1. Lire tous les patients
SELECT * FROM PATIENT ORDER BY nom, prenom;

-- 2. Lire un patient spécifique par ID
SELECT * FROM PATIENT WHERE id_patient = 1;

-- 3. Lire un patient par numéro de sécurité sociale
SELECT * FROM PATIENT WHERE numero_secu = '1850315123456';

-- 4. Lire tous les rendez-vous d'un patient
SELECT 
    r.id_rendez_vous,
    r.date_heure,
    r.duree,
    r.statut,
    p.nom || ' ' || p.prenom AS professionnel,
    e.nom AS etablissement,
    ts.libelle AS type_soin
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.id_patient = 1
ORDER BY r.date_heure DESC;

-- 5. Lire tous les rendez-vous d'un professionnel
SELECT 
    r.id_rendez_vous,
    r.date_heure,
    r.duree,
    r.statut,
    pat.nom || ' ' || pat.prenom AS patient,
    e.nom AS etablissement,
    ts.libelle AS type_soin
FROM RENDEZ_VOUS r
JOIN PATIENT pat ON r.id_patient = pat.id_patient
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.id_professionnel = 1
ORDER BY r.date_heure DESC;

-- 6. Lire toutes les prescriptions d'un patient
SELECT 
    pr.id_prescription,
    pr.date_prescription,
    pr.date_validite,
    pr.statut,
    p.nom || ' ' || p.prenom AS professionnel,
    r.date_heure AS rendez_vous_date
FROM PRESCRIPTION pr
JOIN PROFESSIONNEL p ON pr.id_professionnel = p.id_professionnel
LEFT JOIN RENDEZ_VOUS r ON pr.id_rendez_vous = r.id_rendez_vous
WHERE EXISTS (
    SELECT 1 FROM RENDEZ_VOUS rv 
    WHERE rv.id_rendez_vous = pr.id_rendez_vous 
    AND rv.id_patient = 1
)
ORDER BY pr.date_prescription DESC;

-- 7. Lire les médicaments d'une prescription
SELECT 
    m.nom_commercial,
    m.principe_actif,
    m.dosage,
    pm.quantite,
    pm.posologie
FROM PRESCRIPTION_MEDICAMENT pm
JOIN MEDICAMENT m ON pm.id_medicament = m.id_medicament
WHERE pm.id_prescription = 1;

-- 8. Lire les professionnels par spécialité
SELECT 
    id_professionnel,
    nom || ' ' || prenom AS nom_complet,
    specialite,
    telephone,
    email
FROM PROFESSIONNEL
WHERE specialite = 'Cardiologie'
ORDER BY nom, prenom;

-- 9. Lire les établissements par type
SELECT 
    id_etablissement,
    nom,
    type,
    adresse,
    capacite
FROM ETABLISSEMENT
WHERE type = 'Hôpital'
ORDER BY nom;

-- 10. Lire l'historique complet d'un patient
SELECT 
    r.date_heure,
    r.statut,
    p.nom || ' ' || p.prenom AS professionnel,
    p.specialite,
    ts.libelle AS type_soin,
    e.nom AS etablissement
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
WHERE r.id_patient = 1
ORDER BY r.date_heure DESC;

-- =====================================================
-- UPDATE - Opérations de mise à jour
-- =====================================================

-- 1. Mettre à jour les informations d'un patient
UPDATE PATIENT
SET telephone = '0611111111',
    email = 'jean.dupont.new@email.com',
    adresse = '456 Nouvelle Adresse, 75002 Paris'
WHERE id_patient = 1;

-- 2. Mettre à jour le statut d'un rendez-vous
UPDATE RENDEZ_VOUS
SET statut = 'Confirmé',
    notes = 'Patient a confirmé sa présence'
WHERE id_rendez_vous = 9;

-- 3. Annuler un rendez-vous
UPDATE RENDEZ_VOUS
SET statut = 'Annulé',
    notes = COALESCE(notes, '') || ' - Annulé par le patient le ' || CURRENT_DATE
WHERE id_rendez_vous = 10;

-- 4. Mettre à jour la date et heure d'un rendez-vous
UPDATE RENDEZ_VOUS
SET date_heure = '2024-06-15 14:00:00',
    notes = COALESCE(notes, '') || ' - Rendez-vous reporté'
WHERE id_rendez_vous = 11;

-- 5. Mettre à jour le statut d'une prescription
UPDATE PRESCRIPTION
SET statut = 'Expirée'
WHERE date_validite < CURRENT_DATE
  AND statut = 'Active';

-- 6. Mettre à jour les informations d'un professionnel
UPDATE PROFESSIONNEL
SET telephone = '0622222222',
    email = 'carlos.garcia.new@hospital.fr'
WHERE id_professionnel = 1;

-- 7. Mettre à jour le résultat d'une analyse
UPDATE ANALYSE
SET resultat = 'Résultats normaux, aucun problème détecté',
    statut = 'Terminé',
    date_analyse = CURRENT_DATE
WHERE id_analyse = 9;

-- 8. Mettre à jour la quantité d'un médicament dans une prescription
UPDATE PRESCRIPTION_MEDICAMENT
SET quantite = 30,
    posologie = '1 comprimé matin et soir pendant 15 jours'
WHERE id_prescription = 1 AND id_medicament = 1;

-- =====================================================
-- DELETE - Opérations de suppression
-- =====================================================

-- 1. Supprimer un médicament d'une prescription
DELETE FROM PRESCRIPTION_MEDICAMENT
WHERE id_prescription = 1 AND id_medicament = 2;

-- 2. Supprimer une analyse (si elle n'est pas encore terminée)
DELETE FROM ANALYSE
WHERE id_analyse = 10 AND statut = 'En attente';

-- 3. Supprimer un rendez-vous annulé (après un certain délai)
-- Note: En production, on préfère généralement archiver plutôt que supprimer
DELETE FROM RENDEZ_VOUS
WHERE statut = 'Annulé'
  AND date_creation < CURRENT_DATE - INTERVAL '1 year';

-- 4. Supprimer une prescription expirée (après archivage)
-- Note: À utiliser avec précaution, vérifier les dépendances
-- DELETE FROM PRESCRIPTION
-- WHERE statut = 'Expirée'
--   AND date_validite < CURRENT_DATE - INTERVAL '2 years';

-- =====================================================
-- Requêtes de recherche avancée (partie READ)
-- =====================================================

-- 1. Rechercher des patients par nom (recherche partielle)
SELECT * FROM PATIENT
WHERE UPPER(nom) LIKE UPPER('%Dup%')
   OR UPPER(prenom) LIKE UPPER('%Dup%')
ORDER BY nom, prenom;

-- 2. Rechercher des rendez-vous dans une période
SELECT 
    r.id_rendez_vous,
    r.date_heure,
    pat.nom || ' ' || pat.prenom AS patient,
    p.nom || ' ' || p.prenom AS professionnel,
    r.statut
FROM RENDEZ_VOUS r
JOIN PATIENT pat ON r.id_patient = pat.id_patient
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
WHERE r.date_heure BETWEEN '2024-01-01' AND '2024-03-31'
ORDER BY r.date_heure;

-- 3. Rechercher les rendez-vous à venir d'un patient
SELECT 
    r.id_rendez_vous,
    r.date_heure,
    p.nom || ' ' || p.prenom AS professionnel,
    p.specialite,
    ts.libelle AS type_soin,
    e.nom AS etablissement
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
WHERE r.id_patient = 1
  AND r.date_heure > CURRENT_TIMESTAMP
  AND r.statut NOT IN ('Annulé')
ORDER BY r.date_heure;

-- 4. Rechercher les prescriptions actives d'un patient
SELECT 
    pr.id_prescription,
    pr.date_prescription,
    pr.date_validite,
    p.nom || ' ' || p.prenom AS professionnel,
    COUNT(pm.id_medicament) AS nb_medicaments
FROM PRESCRIPTION pr
JOIN PROFESSIONNEL p ON pr.id_professionnel = p.id_professionnel
LEFT JOIN PRESCRIPTION_MEDICAMENT pm ON pr.id_prescription = pm.id_prescription
WHERE EXISTS (
    SELECT 1 FROM RENDEZ_VOUS rv 
    WHERE rv.id_rendez_vous = pr.id_rendez_vous 
    AND rv.id_patient = 1
)
AND pr.statut = 'Active'
GROUP BY pr.id_prescription, pr.date_prescription, pr.date_validite, p.nom, p.prenom
ORDER BY pr.date_prescription DESC;

