# Guide d'Utilisation - Système de Gestion de Santé

## 📖 Table des Matières

1. [Ordre d'Exécution des Scripts](#ordre-dexécution)
2. [Structure des Données](#structure-des-données)
3. [Exemples d'Utilisation](#exemples-dutilisation)
4. [Validation et Tests](#validation-et-tests)
5. [Visualisation des Diagrammes](#visualisation-des-diagrammes)

## 🔄 Ordre d'Exécution des Scripts

### Phase 1 : Base de Données Opérationnelle

```sql
-- Étape 1 : Créer les tables
\i 02_creation_tables_bd.sql

-- Étape 2 : Insérer les données de test
\i 03_donnees_test.sql

-- Étape 3 : Créer les triggers et validations
\i 07_triggers_validation.sql
```

### Phase 2 : Data Warehouse

```sql
-- Étape 1 : Créer les tables du data warehouse
\i 05_creation_data_warehouse.sql

-- Étape 2 : Insérer les données dans le DW
\i 06_donnees_data_warehouse.sql
```

### Phase 3 : Tests et Requêtes

```sql
-- Tester les opérations CRUD
\i 08_requetes_crud.sql

-- Exécuter les requêtes analytiques
\i 09_requetes_avancees.sql
```

## 📊 Structure des Données

### Tables Principales (BD Opérationnelle)

| Table | Description | Clé Primaire |
|-------|-------------|--------------|
| PATIENT | Informations patients | id_patient |
| PROFESSIONNEL | Professionnels de santé | id_professionnel |
| ETABLISSEMENT | Établissements | id_etablissement |
| RENDEZ_VOUS | Rendez-vous médicaux | id_rendez_vous |
| PRESCRIPTION | Prescriptions | id_prescription |
| MEDICAMENT | Médicaments | id_medicament |
| ANALYSE | Analyses médicales | id_analyse |

### Tables du Data Warehouse

| Table | Type | Description |
|-------|------|-------------|
| F_RENDEZ_VOUS | Fait | Table de fait principale |
| D_TEMPS | Dimension | Dimension temporelle |
| D_PATIENT | Dimension | Dimension patient |
| D_PROFESSIONNEL | Dimension | Dimension professionnel |
| D_ETABLISSEMENT | Dimension | Dimension établissement |
| D_TYPE_SOIN | Dimension | Dimension type de soin |
| D_GEOGRAPHIE | Dimension | Dimension géographique |

## 💡 Exemples d'Utilisation

### 1. Créer un nouveau patient

```sql
INSERT INTO PATIENT (id_patient, nom, prenom, date_naissance, sexe, 
                     adresse, telephone, email, numero_secu)
VALUES (10, 'Nouveau', 'Patient', '1990-01-01', 'M', 
        '123 Rue Exemple', '0612345678', 'patient@email.com', 
        '1900101123456');
```

### 2. Créer un rendez-vous

```sql
INSERT INTO RENDEZ_VOUS (id_rendez_vous, id_patient, id_professionnel, 
                         id_etablissement, id_type_soin, date_heure, 
                         duree, statut)
VALUES (20, 1, 1, 1, 1, '2024-06-20 10:00:00', 30, 'Planifié');
```

### 3. Consulter les rendez-vous d'un patient

```sql
SELECT r.date_heure, p.nom || ' ' || p.prenom AS professionnel,
       ts.libelle AS type_soin, r.statut
FROM RENDEZ_VOUS r
JOIN PROFESSIONNEL p ON r.id_professionnel = p.id_professionnel
JOIN TYPE_SOIN ts ON r.id_type_soin = ts.id_type_soin
WHERE r.id_patient = 1
ORDER BY r.date_heure DESC;
```

### 4. Analyser les rendez-vous par mois (OLAP)

```sql
SELECT dt.annee, dt.mois, dt.libelle_mois,
       COUNT(fr.id_fait) AS nombre_rendez_vous,
       SUM(fr.revenus) AS revenus_totaux
FROM F_RENDEZ_VOUS fr
JOIN D_TEMPS dt ON fr.id_temps = dt.id_temps
WHERE fr.est_termine = TRUE
GROUP BY ROLLUP(dt.annee, dt.mois, dt.libelle_mois)
ORDER BY dt.annee, dt.mois;
```

## ✅ Validation et Tests

### Vérifier l'intégrité des données

```sql
-- Compter les enregistrements par table
SELECT 'PATIENT' as table_name, COUNT(*) FROM PATIENT
UNION ALL SELECT 'PROFESSIONNEL', COUNT(*) FROM PROFESSIONNEL
UNION ALL SELECT 'RENDEZ_VOUS', COUNT(*) FROM RENDEZ_VOUS
UNION ALL SELECT 'PRESCRIPTION', COUNT(*) FROM PRESCRIPTION;
```

### Tester les contraintes

```sql
-- Tenter d'insérer un rendez-vous en conflit (doit échouer)
INSERT INTO RENDEZ_VOUS (id_rendez_vous, id_patient, id_professionnel, 
                         id_etablissement, id_type_soin, date_heure, 
                         duree, statut)
VALUES (21, 1, 1, 1, 1, '2024-01-15 09:00:00', 60, 'Planifié');
-- Devrait générer une erreur de conflit
```

### Vérifier les triggers

```sql
-- Vérifier que les prescriptions expirées sont mises à jour
SELECT id_prescription, date_validite, statut
FROM PRESCRIPTION
WHERE date_validite < CURRENT_DATE
  AND statut = 'Active';
-- Devrait être vide après exécution du trigger
```

## 🎨 Visualisation des Diagrammes

### Option 1 : Mermaid Live Editor
1. Aller sur https://mermaid.live/
2. Copier le contenu d'un diagramme depuis `10_diagrammes_mermaid.md`
3. Coller dans l'éditeur
4. Visualiser et exporter

### Option 2 : VS Code Extension
1. Installer l'extension "Markdown Preview Mermaid Support"
2. Ouvrir `10_diagrammes_mermaid.md`
3. Utiliser la prévisualisation Markdown

### Option 3 : GitHub
- Les diagrammes Mermaid sont automatiquement rendus sur GitHub

## 🔍 Requêtes de Validation Demandées

### 1. Consultation des rendez-vous
Voir fichier `09_requetes_avancees.sql` - Requête #3

### 2. Recherche de professionnels par spécialité
Voir fichier `08_requetes_crud.sql` - Requête #8

### 3. Historique des rendez-vous d'un patient
Voir fichier `09_requetes_avancees.sql` - Requête #3

### 4. Agrégations (nombre de rendez-vous par mois)
Voir fichier `09_requetes_avancees.sql` - Requête #1

## 📋 Checklist de Validation

- [ ] Toutes les tables sont créées sans erreur
- [ ] Les données de test sont insérées
- [ ] Les triggers fonctionnent correctement
- [ ] Les contraintes empêchent les données invalides
- [ ] Les requêtes CRUD fonctionnent
- [ ] Les requêtes analytiques retournent des résultats
- [ ] Le data warehouse est alimenté
- [ ] Les requêtes OLAP fonctionnent
- [ ] Les diagrammes Mermaid s'affichent correctement

## 🐛 Dépannage

### Erreur : "relation does not exist"
- Vérifier que les scripts sont exécutés dans le bon ordre
- Vérifier que vous êtes connecté à la bonne base de données

### Erreur : "violates foreign key constraint"
- Vérifier que les données de référence existent
- Exécuter d'abord `03_donnees_test.sql`

### Erreur : "violates check constraint"
- Vérifier les valeurs insérées (dates, statuts, etc.)
- Consulter les contraintes dans `02_creation_tables_bd.sql`

### Les triggers ne fonctionnent pas
- Vérifier que `07_triggers_validation.sql` a été exécuté
- Vérifier les messages d'erreur dans les logs PostgreSQL

## 📞 Support

Pour toute question ou problème :
1. Vérifier la documentation dans les fichiers .md
2. Consulter les commentaires dans les scripts SQL
3. Vérifier les exemples dans `08_requetes_crud.sql` et `09_requetes_avancees.sql`

