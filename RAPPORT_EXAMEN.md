# Rapport d'Examen - Base de Données et Data Warehouse
## Système de Gestion de Santé

---

## 📋 Résumé Exécutif

Ce projet présente une modélisation complète d'un système de gestion de santé comprenant une base de données opérationnelle normalisée et un entrepôt de données multidimensionnel. Tous les livrables demandés sont fournis avec des scripts SQL complets, des diagrammes et une documentation détaillée.

---

## ✅ A. Base de Données (Modélisation et Implémentation)

### 1. Conception Conceptuelle (EER)

#### Entités Principales Identifiées

1. **PATIENT** : Informations sur les patients (nom, prénom, date de naissance, sexe, adresse, numéro de sécurité sociale)
2. **PROFESSIONNEL** : Professionnels de santé (nom, prénom, spécialité, numéro RPPS)
3. **ETABLISSEMENT** : Établissements de santé (hôpitaux, cliniques, cabinets, laboratoires)
4. **RENDEZ_VOUS** : Rendez-vous médicaux (date/heure, durée, statut)
5. **TYPE_SOIN** : Types de soins disponibles (consultation, examen, etc.)
6. **PRESCRIPTION** : Prescriptions médicales
7. **MEDICAMENT** : Médicaments disponibles
8. **LABORATOIRE** : Laboratoires d'analyses
9. **ANALYSE** : Analyses médicales réalisées

#### Associations et Cardinalités

- **Patient ↔ Rendez-vous** : 1-N (Un patient peut avoir plusieurs rendez-vous)
- **Professionnel ↔ Rendez-vous** : 1-N (Un professionnel peut avoir plusieurs rendez-vous)
- **Établissement ↔ Rendez-vous** : 1-N (Un établissement peut accueillir plusieurs rendez-vous)
- **Type de Soin ↔ Rendez-vous** : 1-N (Un type de soin peut être associé à plusieurs rendez-vous)
- **Rendez-vous ↔ Prescription** : 1-N (Un rendez-vous peut générer plusieurs prescriptions)
- **Prescription ↔ Medicament** : N-N (Une prescription peut contenir plusieurs médicaments)

#### Spécificités EER

- **Héritage** : Établissement peut être spécialisé (Hôpital, Clinique, Cabinet, Laboratoire)
- **Contraintes métier** :
  - Un patient ne peut avoir deux rendez-vous au même moment
  - Un professionnel ne peut avoir deux rendez-vous simultanés
  - Date de naissance doit être dans le passé
  - Date de rendez-vous planifié doit être dans le futur

**Référence** : Voir `01_modele_conceptuel.md` pour le diagramme EER complet

### 2. Transformation en Modèle Relationnel

#### Tables Créées (10 tables)

1. `PATIENT` : Clé primaire `id_patient`, contrainte UNIQUE sur `numero_secu`
2. `PROFESSIONNEL` : Clé primaire `id_professionnel`, contrainte UNIQUE sur `numero_rpps`
3. `ETABLISSEMENT` : Clé primaire `id_etablissement`
4. `TYPE_SOIN` : Clé primaire `id_type_soin`
5. `RENDEZ_VOUS` : Clé primaire `id_rendez_vous`, 4 clés étrangères
6. `PRESCRIPTION` : Clé primaire `id_prescription`, 2 clés étrangères
7. `MEDICAMENT` : Clé primaire `id_medicament`, contrainte UNIQUE sur `code_cip`
8. `PRESCRIPTION_MEDICAMENT` : Clé primaire composite (`id_prescription`, `id_medicament`)
9. `LABORATOIRE` : Clé primaire `id_laboratoire`
10. `ANALYSE` : Clé primaire `id_analyse`, 2 clés étrangères

#### Normalisation

- **3NF (Troisième Forme Normale)** : Toutes les tables sont normalisées
- Élimination des redondances
- Séparation des entités
- Dépendances fonctionnelles respectées

**Référence** : Voir `02_creation_tables_bd.sql` pour les scripts complets

### 3. Implémentation Physique en SQL

#### Scripts de Création

- **Fichier** : `02_creation_tables_bd.sql`
- **Contenu** :
  - 10 tables avec toutes les contraintes
  - PRIMARY KEY, FOREIGN KEY, UNIQUE, NOT NULL, CHECK
  - Index pour améliorer les performances
  - Commentaires sur les tables

#### Contraintes Implémentées

- **PRIMARY KEY** : Sur toutes les tables
- **FOREIGN KEY** : Intégrité référentielle avec ON DELETE CASCADE/RESTRICT
- **UNIQUE** : Numéro de sécurité sociale, numéro RPPS, code CIP
- **NOT NULL** : Champs obligatoires
- **CHECK** : Validation des valeurs (sexe, statut, dates, etc.)

#### Données d'Exemple

- **Fichier** : `03_donnees_test.sql`
- **Contenu** :
  - 8 patients
  - 8 professionnels (différentes spécialités)
  - 7 établissements
  - 10 types de soins
  - 14 rendez-vous
  - 10 prescriptions
  - 10 médicaments
  - 10 associations prescription-médicament
  - 4 laboratoires
  - 10 analyses

**Référence** : Voir `03_donnees_test.sql` pour toutes les données

### 4. Validation par Requêtes SQL

#### Requêtes de Validation Implémentées

1. **Consultation des rendez-vous** :
   ```sql
   SELECT r.date_heure, p.nom, pr.specialite, ts.libelle
   FROM RENDEZ_VOUS r
   JOIN PATIENT p ON r.id_patient = p.id_patient
   JOIN PROFESSIONNEL pr ON r.id_professionnel = pr.id_professionnel
   JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin;
   ```

2. **Recherche de professionnels par spécialité** :
   ```sql
   SELECT nom, prenom, specialite, telephone
   FROM PROFESSIONNEL
   WHERE specialite = 'Cardiologie';
   ```

3. **Historique des rendez-vous d'un patient** :
   ```sql
   SELECT r.date_heure, r.statut, pr.specialite, ts.libelle
   FROM RENDEZ_VOUS r
   JOIN PROFESSIONNEL pr ON r.id_professionnel = pr.id_professionnel
   JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
   WHERE r.id_patient = 1
   ORDER BY r.date_heure DESC;
   ```

4. **Agrégations (nombre de rendez-vous par mois)** :
   ```sql
   SELECT TO_CHAR(date_heure, 'YYYY-MM') AS mois,
          COUNT(*) AS nombre_rendez_vous
   FROM RENDEZ_VOUS
   GROUP BY TO_CHAR(date_heure, 'YYYY-MM')
   ORDER BY mois;
   ```

**Référence** : Voir `08_requetes_crud.sql` et `09_requetes_avancees.sql`

---

## ✅ B. Entrepôt de Données (Data Warehouse)

### 1. Conception Multidimensionnelle

#### Faits Identifiés

1. **F_RENDEZ_VOUS** (Fait principal)
   - Mesures : nombre de rendez-vous, durée totale, revenus, nombre d'annulations, nombre de terminés

2. **F_PRESCRIPTION** (Fait secondaire)
   - Mesures : nombre de prescriptions, nombre de médicaments, coût total

#### Dimensions Identifiées

1. **D_TEMPS** : Dimension temporelle (jour, mois, trimestre, semestre, année)
2. **D_PATIENT** : Dimension patient (avec tranches d'âge)
3. **D_PROFESSIONNEL** : Dimension professionnel (avec ancienneté)
4. **D_ETABLISSEMENT** : Dimension établissement (avec catégorie de taille)
5. **D_TYPE_SOIN** : Dimension type de soin (avec catégorie et tranche de tarif)
6. **D_GEOGRAPHIE** : Dimension géographique (ville, département, région)

#### Schéma Proposé

**Schéma en Étoile** : Une table de fait centrale (`F_RENDEZ_VOUS`) reliée à 6 dimensions

**Référence** : Voir `04_data_warehouse.md` et `10_diagrammes_mermaid.md` (diagramme #3)

### 2. Modélisation de l'Entrepôt

#### Tables de Dimensions

- **D_TEMPS** : 14 attributs (date_complete, jour, mois, trimestre, semestre, annee, etc.)
- **D_PATIENT** : 10 attributs (id_patient_dw, nom, prenom, age, tranche_age, sexe, ville, etc.)
- **D_PROFESSIONNEL** : 8 attributs (id_professionnel_dw, nom, prenom, specialite, anciennete_annees, etc.)
- **D_ETABLISSEMENT** : 9 attributs (id_etablissement_dw, nom, type, ville, capacite, taille_categorie, etc.)
- **D_TYPE_SOIN** : 7 attributs (id_type_soin_dw, libelle, categorie, duree_moyenne, tarif, tranche_tarif)
- **D_GEOGRAPHIE** : 5 attributs (id_geographie, ville, departement, region, code_postal)

#### Tables de Faits

- **F_RENDEZ_VOUS** : 7 mesures + 6 clés étrangères vers les dimensions
- **F_PRESCRIPTION** : 4 mesures + 3 clés étrangères

#### Justification du Grain

**Grain choisi** : Un enregistrement par rendez-vous médical

**Justification** :
- Permet l'analyse au niveau le plus détaillé
- Facilite les agrégations à différents niveaux
- Supporte l'analyse des tendances temporelles
- Permet l'analyse de l'assiduité patient par patient
- Permet l'évaluation de la performance des professionnels

**Référence** : Voir `04_data_warehouse.md` section 3

### 3. Implémentation SQL de l'Entrepôt

#### Scripts de Création

- **Fichier** : `05_creation_data_warehouse.sql`
- **Contenu** :
  - 6 tables de dimensions
  - 2 tables de faits
  - Index pour requêtes analytiques
  - Clés de substitution (surrogate keys)

#### Mécanismes ETL (Conceptuel)

1. **Extraction** : Données depuis la BD opérationnelle
2. **Transformation** :
   - Nettoyage et validation
   - Enrichissement (tranches d'âge, ancienneté, catégorisation)
   - Calcul des revenus
   - Génération des clés de substitution
3. **Chargement** : Insertion dans les tables du DW (chargement incrémental)

**Référence** : Voir `04_data_warehouse.md` section 6

### 4. Exemples de Requêtes Analytiques

#### Requêtes OLAP Implémentées

1. **Analyse de l'assiduité des patients** :
   ```sql
   SELECT tranche_age, sexe,
          COUNT(*) AS total_rendez_vous,
          COUNT(CASE WHEN est_termine THEN 1 END) AS termines,
          ROUND(COUNT(CASE WHEN est_termine THEN 1 END)::NUMERIC / 
                COUNT(*) * 100, 2) AS taux_assiduite
   FROM F_RENDEZ_VOUS fr
   JOIN D_PATIENT dpat ON fr.id_patient_dw = dpat.id_patient_dw
   GROUP BY tranche_age, sexe;
   ```

2. **Répartition géographique des rendez-vous** :
   ```sql
   SELECT dg.region, dg.departement, dg.ville,
          COUNT(fr.id_fait) AS nombre_rendez_vous,
          SUM(fr.revenus) AS revenus_totaux
   FROM F_RENDEZ_VOUS fr
   JOIN D_GEOGRAPHIE dg ON fr.id_geographie = dg.id_geographie
   GROUP BY ROLLUP(dg.region, dg.departement, dg.ville);
   ```

3. **Efficacité des prescriptions** :
   ```sql
   SELECT COUNT(*) AS nombre_prescriptions,
          SUM(nb_medicaments) AS total_medicaments,
          AVG(nb_medicaments) AS moyenne_medicaments_par_prescription
   FROM F_PRESCRIPTION;
   ```

4. **Requêtes avec ROLLUP, CUBE, GROUPING SETS** :
   - Analyse par mois avec ROLLUP
   - Analyse croisée spécialité x région avec CUBE
   - Analyse flexible avec GROUPING SETS

**Référence** : Voir `09_requetes_avancees.sql` partie B (12 requêtes OLAP)

---

## ✅ C. Livrables

### Documentation

- ✅ **01_modele_conceptuel.md** : Diagramme EER, schéma relationnel, explications
- ✅ **04_data_warehouse.md** : Modèle multidimensionnel, schéma en étoile, ETL
- ✅ **10_diagrammes_mermaid.md** : 10 diagrammes au format Mermaid
- ✅ **README.md** : Documentation principale
- ✅ **00_guide_utilisation.md** : Guide d'utilisation détaillé
- ✅ **INDEX_FICHIERS.md** : Index complet des fichiers
- ✅ **RAPPORT_EXAMEN.md** : Ce rapport

### Scripts SQL

#### Base de Données Opérationnelle
- ✅ **02_creation_tables_bd.sql** : Création des 10 tables
- ✅ **03_donnees_test.sql** : Insertion de données de test
- ✅ **07_triggers_validation.sql** : 10 triggers de validation
- ✅ **08_requetes_crud.sql** : 27 requêtes CRUD
- ✅ **09_requetes_avancees.sql** : 22 requêtes analytiques

#### Data Warehouse
- ✅ **05_creation_data_warehouse.sql** : Création des 8 tables (6 dimensions + 2 faits)
- ✅ **06_donnees_data_warehouse.sql** : Insertion de données dans le DW

---

## 🎯 Points d'Attention Respectés

### ✅ Formalisme
- EER → Relationnel → SQL : Respecté
- Diagrammes au format Mermaid : Fournis
- Documentation complète : Fournie

### ✅ Extensibilité
- Structure modulaire : Permet l'ajout de nouveaux acteurs
- Support nouveaux types de soins : Table TYPE_SOIN extensible
- Dimensions DW modulaires : Facile d'ajouter de nouvelles dimensions

### ✅ Contraintes Métier
- Un patient ne peut avoir deux rendez-vous au même moment : **Trigger implémenté**
- Un professionnel ne peut avoir deux rendez-vous simultanés : **Trigger implémenté**
- Validation des dates : **Triggers implémentés**
- Contrôle capacité établissement : **Trigger implémenté**

### ✅ Données Temporelles
- Dimension D_TEMPS complète : Jour, mois, trimestre, semestre, année
- Support analyse longitudinale : Requêtes temporelles avec ROLLUP
- Historique des rendez-vous : Requêtes d'historique implémentées

---

## 📊 Statistiques du Projet

- **Fichiers créés** : 13 fichiers
- **Tables BD opérationnelle** : 10 tables
- **Tables Data Warehouse** : 8 tables
- **Triggers** : 10 triggers
- **Requêtes CRUD** : 27 requêtes
- **Requêtes analytiques** : 22 requêtes
- **Diagrammes Mermaid** : 10 diagrammes
- **Lignes de code SQL** : ~2000+ lignes

---

## 🚀 Utilisation

### Installation Rapide

```bash
# 1. Créer la base de données
createdb sante_db

# 2. Exécuter les scripts dans l'ordre
psql -d sante_db -f 02_creation_tables_bd.sql
psql -d sante_db -f 03_donnees_test.sql
psql -d sante_db -f 07_triggers_validation.sql
psql -d sante_db -f 05_creation_data_warehouse.sql
psql -d sante_db -f 06_donnees_data_warehouse.sql
```

### Visualisation des Diagrammes

Les diagrammes Mermaid peuvent être visualisés :
- Sur https://mermaid.live/
- Avec l'extension VS Code "Markdown Preview Mermaid Support"
- Directement sur GitHub (rendu automatique)

---

## ✅ Conclusion

Tous les éléments demandés pour l'examen ont été implémentés :

1. ✅ Modèle conceptuel EER complet
2. ✅ Modèle relationnel normalisé (3NF)
3. ✅ Implémentation SQL complète
4. ✅ Données de test
5. ✅ Triggers de validation
6. ✅ Requêtes CRUD
7. ✅ Requêtes avancées
8. ✅ Modèle multidimensionnel (schéma en étoile)
9. ✅ Implémentation du data warehouse
10. ✅ Requêtes OLAP (ROLLUP, CUBE, GROUPING SETS)
11. ✅ Diagrammes Mermaid
12. ✅ Documentation complète

Le système est prêt pour l'évaluation et peut être facilement étendu pour répondre à de nouveaux besoins.

---

**Date** : 2024  
**Auteur** : Étudiant - Examen Base de Données et Data Warehouse  
**Version** : 1.0

