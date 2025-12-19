-- =====================================================
-- Requêtes Avancées et Analytiques (OLAP)
-- Système de Gestion de Santé
-- =====================================================

-- =====================================================
-- PARTIE A: Requêtes Analytiques sur la BD Opérationnelle
-- =====================================================

-- 1. Nombre de rendez-vous par mois
SELECT 
    TO_CHAR(date_heure, 'YYYY-MM') AS mois,
    COUNT(*) AS nombre_rendez_vous,
    COUNT(CASE WHEN statut = 'Terminé' THEN 1 END) AS termines,
    COUNT(CASE WHEN statut = 'Annulé' THEN 1 END) AS annules,
    COUNT(CASE WHEN statut = 'Planifié' THEN 1 END) AS planifies
FROM RENDEZ_VOUS
GROUP BY TO_CHAR(date_heure, 'YYYY-MM')
ORDER BY mois DESC;

-- 2. Nombre de rendez-vous par spécialité
SELECT 
    p.specialite,
    COUNT(*) AS nombre_rendez_vous,
    COUNT(DISTINCT r.id_patient) AS nombre_patients_uniques,
    AVG(r.duree) AS duree_moyenne,
    SUM(ts.tarif) AS revenus_totaux
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.statut = 'Terminé'
GROUP BY p.specialite
ORDER BY nombre_rendez_vous DESC;

-- 3. Historique des rendez-vous d'un patient avec détails
SELECT 
    r.date_heure,
    r.statut,
    p.nom || ' ' || p.prenom AS professionnel,
    p.specialite,
    ts.libelle AS type_soin,
    ts.tarif,
    e.nom AS etablissement,
    e.type AS type_etablissement
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
WHERE r.id_patient = 1
ORDER BY r.date_heure DESC;

-- 4. Taux d'assiduité des patients (présence vs annulation)
SELECT 
    pat.id_patient,
    pat.nom || ' ' || pat.prenom AS patient,
    COUNT(*) AS total_rendez_vous,
    COUNT(CASE WHEN r.statut = 'Terminé' THEN 1 END) AS rendez_vous_termines,
    COUNT(CASE WHEN r.statut = 'Annulé' THEN 1 END) AS rendez_vous_annules,
    ROUND(
        COUNT(CASE WHEN r.statut = 'Terminé' THEN 1 END)::NUMERIC / 
        NULLIF(COUNT(*), 0) * 100, 
        2
    ) AS taux_assiduite_pourcent
FROM PATIENT pat
LEFT JOIN RENDEZ_VOUS r ON pat.id_patient = r.id_patient
GROUP BY pat.id_patient, pat.nom, pat.prenom
HAVING COUNT(*) > 0
ORDER BY taux_assiduite_pourcent DESC;

-- 5. Répartition géographique des rendez-vous
SELECT 
    SUBSTRING(e.adresse FROM '([0-9]{5})') AS code_postal,
    CASE 
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '75%' THEN 'Paris'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '69%' THEN 'Lyon'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '13%' THEN 'Marseille'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '33%' THEN 'Bordeaux'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '31%' THEN 'Toulouse'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '59%' THEN 'Lille'
        WHEN SUBSTRING(e.adresse FROM '([0-9]{5})') LIKE '67%' THEN 'Strasbourg'
        ELSE 'Autre'
    END AS ville,
    COUNT(*) AS nombre_rendez_vous,
    COUNT(DISTINCT r.id_patient) AS nombre_patients
FROM RENDEZ_VOUS r
JOIN ETABLISSEMENT e ON r.id_etablissement = e.id_etablissement
GROUP BY code_postal, ville
ORDER BY nombre_rendez_vous DESC;

-- 6. Efficacité des prescriptions (nombre de médicaments par prescription)
SELECT 
    pr.id_prescription,
    pr.date_prescription,
    p.nom || ' ' || p.prenom AS professionnel,
    COUNT(pm.id_medicament) AS nombre_medicaments,
    STRING_AGG(m.nom_commercial, ', ') AS medicaments
FROM PRESCRIPTION pr
JOIN PROFESSIONNEL p ON pr.id_professionnel = p.id_professionnel
LEFT JOIN PRESCRIPTION_MEDICAMENT pm ON pr.id_prescription = pm.id_prescription
LEFT JOIN MEDICAMENT m ON pm.id_medicament = m.id_medicament
WHERE pr.statut = 'Active'
GROUP BY pr.id_prescription, pr.date_prescription, p.nom, p.prenom
ORDER BY nombre_medicaments DESC, pr.date_prescription DESC;

-- 7. Professionnels les plus sollicités
SELECT 
    p.id_professionnel,
    p.nom || ' ' || p.prenom AS professionnel,
    p.specialite,
    COUNT(r.id_rendez_vous) AS nombre_rendez_vous,
    COUNT(DISTINCT r.id_patient) AS nombre_patients,
    AVG(r.duree) AS duree_moyenne,
    SUM(ts.tarif) AS revenus_totaux
FROM PROFESSIONNEL p
LEFT JOIN RENDEZ_VOUS r ON p.id_professionnel = r.id_professionnel
LEFT JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.statut = 'Terminé' OR r.statut IS NULL
GROUP BY p.id_professionnel, p.nom, p.prenom, p.specialite
ORDER BY nombre_rendez_vous DESC;

-- 8. Analyse des rendez-vous par tranche horaire
SELECT 
    EXTRACT(HOUR FROM date_heure) AS heure,
    COUNT(*) AS nombre_rendez_vous,
    AVG(duree) AS duree_moyenne
FROM RENDEZ_VOUS
WHERE statut = 'Terminé'
GROUP BY EXTRACT(HOUR FROM date_heure)
ORDER BY heure;

-- 9. Patients avec le plus de rendez-vous
SELECT 
    pat.id_patient,
    pat.nom || ' ' || pat.prenom AS patient,
    pat.sexe,
    EXTRACT(YEAR FROM AGE(pat.date_naissance)) AS age,
    COUNT(r.id_rendez_vous) AS nombre_rendez_vous,
    COUNT(CASE WHEN r.statut = 'Terminé' THEN 1 END) AS termines,
    COUNT(CASE WHEN r.statut = 'Annulé' THEN 1 END) AS annules
FROM PATIENT pat
LEFT JOIN RENDEZ_VOUS r ON pat.id_patient = r.id_patient
GROUP BY pat.id_patient, pat.nom, pat.prenom, pat.sexe, pat.date_naissance
HAVING COUNT(r.id_rendez_vous) > 0
ORDER BY nombre_rendez_vous DESC;

-- 10. Revenus par établissement
SELECT 
    e.id_etablissement,
    e.nom AS etablissement,
    e.type,
    COUNT(r.id_rendez_vous) AS nombre_rendez_vous,
    SUM(ts.tarif) AS revenus_totaux,
    AVG(ts.tarif) AS revenu_moyen,
    SUM(r.duree) AS duree_totale_minutes
FROM ETABLISSEMENT e
LEFT JOIN RENDEZ_VOUS r ON e.id_etablissement = r.id_etablissement
LEFT JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.statut = 'Terminé' OR r.statut IS NULL
GROUP BY e.id_etablissement, e.nom, e.type
ORDER BY revenus_totaux DESC NULLS LAST;

-- =====================================================
-- PARTIE B: Requêtes OLAP sur le Data Warehouse
-- =====================================================

-- 1. Analyse des rendez-vous par mois avec ROLLUP
SELECT 
    dt.annee,
    dt.mois,
    dt.libelle_mois,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    SUM(fr.duree_minutes) AS duree_totale,
    COUNT(CASE WHEN fr.est_annule THEN 1 END) AS annules,
    COUNT(CASE WHEN fr.est_termine THEN 1 END) AS termines
FROM F_RENDEZ_VOUS fr
JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
GROUP BY ROLLUP(dt.annee, dt.mois, dt.libelle_mois)
ORDER BY dt.annee, dt.mois;

-- 2. Analyse par spécialité et région avec CUBE
SELECT 
    dp.specialite,
    dg.region,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    AVG(fr.duree_minutes) AS duree_moyenne
FROM F_RENDEZ_VOUS fr
JOIN D_PROFESSIONNEL dp ON fr.id_professionnel_dw = dp.id_professionnel_dw
JOIN D_GEOGRAPHIE dg ON fr.id_geographie = dg.id_geographie
GROUP BY CUBE(dp.specialite, dg.region)
ORDER BY dp.specialite, dg.region;

-- 3. Analyse de l'assiduité des patients par tranche d'âge
SELECT 
    dpat.tranche_age,
    dpat.sexe,
    COUNT(fr.id_fait) AS total_rendez_vous,
    COUNT(CASE WHEN fr.est_termine THEN 1 END) AS termines,
    COUNT(CASE WHEN fr.est_annule THEN 1 END) AS annules,
    ROUND(
        COUNT(CASE WHEN fr.est_termine THEN 1 END)::NUMERIC / 
        NULLIF(COUNT(fr.id_fait), 0) * 100, 
        2
    ) AS taux_assiduite
FROM F_RENDEZ_VOUS fr
JOIN D_PATIENT dpat ON fr.id_patient_dw = dpat.id_patient_dw
GROUP BY dpat.tranche_age, dpat.sexe
ORDER BY dpat.tranche_age, dpat.sexe;

-- 4. Répartition géographique des rendez-vous (OLAP)
SELECT 
    dg.region,
    dg.departement,
    dg.ville,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    COUNT(DISTINCT fr.id_patient_dw) AS nombre_patients,
    COUNT(DISTINCT fr.id_professionnel_dw) AS nombre_professionnels
FROM F_RENDEZ_VOUS fr
JOIN D_GEOGRAPHIE dg ON fr.id_geographie = dg.id_geographie
GROUP BY ROLLUP(dg.region, dg.departement, dg.ville)
ORDER BY dg.region, dg.departement, dg.ville;

-- 5. Performance des établissements par type et taille
SELECT 
    detab.type,
    detab.taille_categorie,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    AVG(fr.revenus) AS revenu_moyen_par_rdv,
    SUM(fr.duree_minutes) AS duree_totale_heures,
    COUNT(DISTINCT fr.id_patient_dw) AS nombre_patients_uniques
FROM F_RENDEZ_VOUS fr
JOIN D_ETABLISSEMENT detab ON fr.id_etablissement_dw = detab.id_etablissement_dw
WHERE fr.est_termine = TRUE
GROUP BY detab.type, detab.taille_categorie
ORDER BY revenus_totaux DESC;

-- 6. Analyse temporelle avec GROUPING SETS
SELECT 
    dt.annee,
    dt.trimestre,
    dt.mois,
    dts.categorie AS categorie_soin,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus
FROM F_RENDEZ_VOUS fr
JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
JOIN D_TYPE_SOIN dts ON fr.id_type_soin_dw = dts.id_type_soin_dw
GROUP BY GROUPING SETS (
    (dt.annee),
    (dt.annee, dt.trimestre),
    (dt.annee, dt.trimestre, dt.mois),
    (dt.annee, dts.categorie),
    (dt.annee, dt.trimestre, dts.categorie)
)
ORDER BY dt.annee, dt.trimestre, dt.mois, dts.categorie;

-- 7. Analyse des professionnels par ancienneté
SELECT 
    dp.tranche_anciennete,
    dp.specialite,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    AVG(fr.duree_minutes) AS duree_moyenne,
    COUNT(DISTINCT fr.id_patient_dw) AS nombre_patients
FROM F_RENDEZ_VOUS fr
JOIN D_PROFESSIONNEL dp ON fr.id_professionnel_dw = dp.id_professionnel_dw
WHERE fr.est_termine = TRUE
GROUP BY dp.tranche_anciennete, dp.specialite
ORDER BY dp.tranche_anciennete, nombre_rendez_vous DESC;

-- 8. Analyse des types de soins par tranche de tarif
SELECT 
    dts.tranche_tarif,
    dts.categorie,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    AVG(fr.duree_minutes) AS duree_moyenne,
    COUNT(CASE WHEN fr.est_annule THEN 1 END) AS annules,
    ROUND(
        COUNT(CASE WHEN fr.est_annule THEN 1 END)::NUMERIC / 
        NULLIF(COUNT(fr.id_fait), 0) * 100, 
        2
    ) AS taux_annulation
FROM F_RENDEZ_VOUS fr
JOIN D_TYPE_SOIN dts ON fr.id_type_soin_dw = dts.id_type_soin_dw
GROUP BY dts.tranche_tarif, dts.categorie
ORDER BY dts.tranche_tarif;

-- 9. Comparaison semestrielle des revenus
SELECT 
    dt.semestre,
    dt.libelle_semestre,
    dt.annee,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS revenus_totaux,
    AVG(fr.revenus) AS revenu_moyen,
    SUM(fr.duree_minutes) / 60.0 AS duree_totale_heures
FROM F_RENDEZ_VOUS fr
JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
WHERE fr.est_termine = TRUE
GROUP BY dt.semestre, dt.libelle_semestre, dt.annee
ORDER BY dt.annee, dt.semestre;

-- 10. Analyse croisée: Région x Spécialité x Type établissement (PIVOT-like)
SELECT 
    dg.region,
    COUNT(CASE WHEN dp.specialite = 'Cardiologie' THEN 1 END) AS cardiologie,
    COUNT(CASE WHEN dp.specialite = 'Dermatologie' THEN 1 END) AS dermatologie,
    COUNT(CASE WHEN dp.specialite = 'Pédiatrie' THEN 1 END) AS pediatrie,
    COUNT(CASE WHEN dp.specialite = 'Gynécologie' THEN 1 END) AS gynecologie,
    COUNT(CASE WHEN dp.specialite = 'Neurologie' THEN 1 END) AS neurologie,
    COUNT(fr.id_fait) AS total_rendez_vous
FROM F_RENDEZ_VOUS fr
JOIN D_GEOGRAPHIE dg ON fr.id_geographie = dg.id_geographie
JOIN D_PROFESSIONNEL dp ON fr.id_professionnel_dw = dp.id_professionnel_dw
GROUP BY dg.region
ORDER BY total_rendez_vous DESC;

-- 11. Tendance mensuelle des rendez-vous (avec calcul de variation)
WITH monthly_stats AS (
    SELECT 
        dt.annee,
        dt.mois,
        dt.libelle_mois,
        COUNT(fr.id_fait) AS nombre_rendez_vous,
        SUM(fr.revenus) AS revenus
    FROM F_RENDEZ_VOUS fr
    JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
    WHERE fr.est_termine = TRUE
    GROUP BY dt.annee, dt.mois, dt.libelle_mois
)
SELECT 
    annee,
    mois,
    libelle_mois,
    nombre_rendez_vous,
    revenus,
    LAG(nombre_rendez_vous) OVER (ORDER BY annee, mois) AS prev_nombre,
    LAG(revenus) OVER (ORDER BY annee, mois) AS prev_revenus,
    ROUND(
        (nombre_rendez_vous - LAG(nombre_rendez_vous) OVER (ORDER BY annee, mois))::NUMERIC / 
        NULLIF(LAG(nombre_rendez_vous) OVER (ORDER BY annee, mois), 0) * 100, 
        2
    ) AS variation_pourcent
FROM monthly_stats
ORDER BY annee, mois;

-- 12. Top 5 des patients les plus fréquents par région
SELECT 
    dg.region,
    dpat.nom || ' ' || dpat.prenom AS patient,
    dpat.tranche_age,
    COUNT(fr.id_fait) AS nombre_rendez_vous,
    SUM(fr.revenus) AS cout_total
FROM F_RENDEZ_VOUS fr
JOIN D_PATIENT dpat ON fr.id_patient_dw = dpat.id_patient_dw
JOIN D_GEOGRAPHIE dg ON fr.id_geographie = dg.id_geographie
WHERE fr.est_termine = TRUE
GROUP BY dg.region, dpat.id_patient_dw, dpat.nom, dpat.prenom, dpat.tranche_age
HAVING COUNT(fr.id_fait) >= 2
QUALIFY ROW_NUMBER() OVER (PARTITION BY dg.region ORDER BY COUNT(fr.id_fait) DESC) <= 5
ORDER BY dg.region, nombre_rendez_vous DESC;

-- Note: QUALIFY n'est pas supporté par tous les SGBD. Alternative pour PostgreSQL:
-- Utiliser une sous-requête avec ROW_NUMBER() si nécessaire

