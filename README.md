# Système de Gestion de Santé - Base de Données et Data Warehouse

## 📋 Description du Projet

Ce projet présente une modélisation complète d'un système de gestion de santé comprenant :
- Une base de données opérationnelle (modèle relationnel normalisé)
- Un entrepôt de données (data warehouse) avec modèle multidimensionnel
- Des scripts SQL complets pour la création, l'alimentation et l'analyse

## 📁 Structure des Fichiers

### Documentation
- **01_modele_conceptuel.md** : Modèle conceptuel EER, modèle relationnel et justifications
- **04_data_warehouse.md** : Conception du data warehouse, schéma en étoile, mécanismes ETL
- **10_diagrammes_mermaid.md** : Tous les diagrammes au format Mermaid

### Scripts SQL - Base de Données Opérationnelle
- **02_creation_tables_bd.sql** : Création de toutes les tables avec contraintes et index
- **03_donnees_test.sql** : Insertion de données de test pour toutes les tables
- **07_triggers_validation.sql** : Triggers et fonctions de validation des données
- **08_requetes_crud.sql** : Requêtes CRUD (Create, Read, Update, Delete)
- **09_requetes_avancees.sql** : Requêtes analytiques avancées et OLAP

### Scripts SQL - Data Warehouse
- **05_creation_data_warehouse.sql** : Création des tables de dimensions et de faits
- **06_donnees_data_warehouse.sql** : Insertion de données dans le data warehouse

## 🚀 Installation et Utilisation

### Prérequis
- PostgreSQL 12+ (ou autre SGBD compatible SQL standard)
- Outil de visualisation Mermaid (pour les diagrammes)

### Installation

1. **Créer la base de données opérationnelle** :
```sql
-- Exécuter dans l'ordre :
-- 1. 02_creation_tables_bd.sql
-- 2. 03_donnees_test.sql
-- 3. 07_triggers_validation.sql
```

2. **Créer le data warehouse** :
```sql
-- Exécuter dans l'ordre :
-- 1. 05_creation_data_warehouse.sql
-- 2. 06_donnees_data_warehouse.sql
```

3. **Tester les requêtes** :
```sql
-- Requêtes CRUD : 08_requetes_crud.sql
-- Requêtes avancées : 09_requetes_avancees.sql
```

## 📊 Modèle de Données

### Base de Données Opérationnelle

**Entités principales** :
- `PATIENT` : Informations sur les patients
- `PROFESSIONNEL` : Professionnels de santé
- `ETABLISSEMENT` : Établissements de santé
- `RENDEZ_VOUS` : Rendez-vous médicaux
- `PRESCRIPTION` : Prescriptions médicales
- `MEDICAMENT` : Médicaments
- `ANALYSE` : Analyses médicales
- `LABORATOIRE` : Laboratoires d'analyses
- `TYPE_SOIN` : Types de soins disponibles

### Data Warehouse

**Schéma en étoile** avec :
- **Table de fait** : `F_RENDEZ_VOUS`
- **Dimensions** :
  - `D_TEMPS` : Dimension temporelle
  - `D_PATIENT` : Dimension patient
  - `D_PROFESSIONNEL` : Dimension professionnel
  - `D_ETABLISSEMENT` : Dimension établissement
  - `D_TYPE_SOIN` : Dimension type de soin
  - `D_GEOGRAPHIE` : Dimension géographique

## 🔍 Fonctionnalités Principales

### Contraintes et Validations
- ✅ Vérification des conflits de rendez-vous (patient et professionnel)
- ✅ Validation des dates (naissance, rendez-vous, prescriptions)
- ✅ Contrôle de la capacité des établissements
- ✅ Mise à jour automatique des statuts (prescriptions expirées, analyses)

### Requêtes Disponibles

#### CRUD
- Création de patients, professionnels, rendez-vous, prescriptions
- Lecture avec jointures complexes
- Mise à jour des informations
- Suppression sécurisée

#### Requêtes Analytiques
- Nombre de rendez-vous par mois/spécialité/région
- Taux d'assiduité des patients
- Répartition géographique
- Efficacité des prescriptions
- Performance des professionnels et établissements

#### Requêtes OLAP
- GROUP BY avec ROLLUP, CUBE, GROUPING SETS
- Analyses multidimensionnelles
- Comparaisons temporelles
- Analyses croisées

## 📈 Exemples de Requêtes

### Consultation des rendez-vous
```sql
SELECT r.date_heure, p.nom || ' ' || p.prenom AS patient,
       pr.nom || ' ' || pr.prenom AS professionnel,
       ts.libelle AS type_soin
FROM RENDEZ_VOUS r
JOIN PATIENT p ON r.id_patient = p.id_patient
JOIN PROFESSIONNEL pr ON r.id_professionnel = pr.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.statut = 'Terminé'
ORDER BY r.date_heure DESC;
```

### Recherche de professionnels par spécialité
```sql
SELECT nom || ' ' || prenom AS professionnel, specialite, telephone
FROM PROFESSIONNEL
WHERE specialite = 'Cardiologie'
ORDER BY nom;
```

### Historique des rendez-vous d'un patient
```sql
SELECT r.date_heure, r.statut, pr.specialite, ts.libelle
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL pr ON r.id_professionnel = pr.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.id_patient = 1
ORDER BY r.date_heure DESC;
```

### Analyse OLAP : Rendez-vous par mois avec ROLLUP
```sql
SELECT dt.annee, dt.mois, dt.libelle_mois,
       COUNT(fr.id_fait) AS nombre_rendez_vous,
       SUM(fr.revenus) AS revenus_totaux
FROM F_RENDEZ_VOUS fr
JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
GROUP BY ROLLUP(dt.annee, dt.mois, dt.libelle_mois)
ORDER BY dt.annee, dt.mois;
```

## 🎯 Points d'Attention

### Contraintes Métier
- Un patient ne peut avoir deux rendez-vous au même moment
- Un professionnel ne peut avoir deux rendez-vous simultanés
- Les dates de rendez-vous planifiés doivent être dans le futur
- Les prescriptions ont une date de validité (3 mois par défaut)

### Extensibilité
- Structure modulaire permettant l'ajout de nouveaux acteurs
- Support pour de nouveaux types de soins
- Possibilité d'ajouter de nouvelles dimensions au data warehouse

### Performance
- Index créés sur les colonnes fréquemment utilisées
- Agrégations pré-calculées dans le data warehouse
- Optimisation des requêtes avec EXPLAIN ANALYZE

## 📝 Notes Techniques

- **Normalisation** : Modèle en 3NF (troisième forme normale)
- **Intégrité référentielle** : Clés étrangères avec actions ON DELETE appropriées
- **Audit** : Table d'audit pour tracer les modifications de rendez-vous
- **Triggers** : Validation automatique des données à l'insertion/mise à jour

## 🔄 Processus ETL (Conceptuel)

1. **Extraction** : Données depuis la BD opérationnelle
2. **Transformation** :
   - Nettoyage et validation
   - Enrichissement (tranches d'âge, ancienneté, etc.)
   - Calcul des agrégats
3. **Chargement** : Insertion dans les tables du data warehouse

## 📚 Références

- Modèle EER avec héritage et contraintes
- Schéma relationnel normalisé
- Modèle multidimensionnel (étoile)
- Requêtes SQL standard et OLAP

## 👤 Auteur

Projet réalisé dans le cadre d'un examen de Base de Données et Data Warehouse.

## 📄 Licence

Ce projet est fourni à des fins éducatives.

