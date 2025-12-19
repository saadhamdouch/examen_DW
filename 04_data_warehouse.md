# Modèle Multidimensionnel - Data Warehouse

## 1. Conception Multidimensionnelle

### Faits Identifiés

#### Fait Principal: Rendez-vous Médical
- **Mesures** :
  - Nombre de rendez-vous
  - Durée totale des rendez-vous
  - Revenus générés (basés sur tarifs)
  - Taux d'annulation
  - Taux de présence

#### Fait Secondaire: Prescription
- **Mesures** :
  - Nombre de prescriptions
  - Nombre de médicaments prescrits
  - Coût moyen des prescriptions

#### Fait Secondaire: Analyse Médicale
- **Mesures** :
  - Nombre d'analyses réalisées
  - Délai moyen de réalisation
  - Taux de résultats anormaux

### Dimensions Identifiées

1. **Dimension Temps** (D_TEMPS)
   - Granularité : Jour
   - Attributs : id_temps, date_complete, jour, mois, trimestre, semestre, annee, jour_semaine, est_weekend, est_ferie

2. **Dimension Patient** (D_PATIENT)
   - Attributs : id_patient, nom, prenom, age, tranche_age, sexe, ville, departement, region

3. **Dimension Professionnel** (D_PROFESSIONNEL)
   - Attributs : id_professionnel, nom, prenom, specialite, anciennete, type_etablissement

4. **Dimension Établissement** (D_ETABLISSEMENT)
   - Attributs : id_etablissement, nom, type, ville, departement, region, capacite, taille_categorie

5. **Dimension Type de Soin** (D_TYPE_SOIN)
   - Attributs : id_type_soin, libelle, categorie, duree_moyenne, tarif, tranche_tarif

6. **Dimension Géographique** (D_GEOGRAPHIE)
   - Attributs : id_geographie, ville, departement, region, code_postal

## 2. Schéma en Étoile

```
                    F_RENDEZ_VOUS
                         |
        +----------------+----------------+
        |                |                |
   D_TEMPS        D_PATIENT        D_PROFESSIONNEL
        |                |                |
   D_ETABLISSEMENT  D_TYPE_SOIN    D_GEOGRAPHIE
```

## 3. Justification du Grain

**Grain choisi** : Un enregistrement par rendez-vous médical

**Justification** :
- Permet l'analyse au niveau le plus détaillé
- Facilite les agrégations à différents niveaux (jour, mois, année)
- Permet l'analyse des tendances et patterns temporels
- Supporte l'analyse de l'assiduité patient par patient
- Permet l'évaluation de la performance des professionnels

## 4. Tables de Dimensions

### D_TEMPS
- Clé de substitution : id_temps (surrogate key)
- Clé naturelle : date_complete
- Hiérarchies : Jour → Mois → Trimestre → Semestre → Année

### D_PATIENT
- Clé de substitution : id_patient_dw
- Clé naturelle : id_patient (de la BD opérationnelle)
- Agrégations possibles : par tranche d'âge, par sexe, par région

### D_PROFESSIONNEL
- Clé de substitution : id_professionnel_dw
- Clé naturelle : id_professionnel (de la BD opérationnelle)
- Agrégations possibles : par spécialité, par ancienneté

### D_ETABLISSEMENT
- Clé de substitution : id_etablissement_dw
- Clé naturelle : id_etablissement (de la BD opérationnelle)
- Agrégations possibles : par type, par région, par taille

### D_TYPE_SOIN
- Clé de substitution : id_type_soin_dw
- Clé naturelle : id_type_soin (de la BD opérationnelle)
- Agrégations possibles : par catégorie, par tranche de tarif

## 5. Table de Fait

### F_RENDEZ_VOUS
- **Clés étrangères** : Vers toutes les dimensions
- **Mesures** :
  - nb_rendez_vous (COUNT) : Nombre de rendez-vous
  - duree_totale (SUM) : Durée totale en minutes
  - revenus (SUM) : Revenus générés
  - nb_annules (COUNT) : Nombre d'annulations
  - nb_termines (COUNT) : Nombre de rendez-vous terminés

## 6. Mécanismes ETL (Conceptuel)

### Extraction (Extract)
- Source : Base de données opérationnelle
- Tables sources : RENDEZ_VOUS, PATIENT, PROFESSIONNEL, ETABLISSEMENT, TYPE_SOIN
- Fréquence : Quotidienne (chargement incrémental)

### Transformation (Transform)
1. **Nettoyage** :
   - Vérification de l'intégrité des données
   - Gestion des valeurs nulles
   - Normalisation des formats

2. **Enrichissement** :
   - Calcul des tranches d'âge
   - Calcul de l'ancienneté des professionnels
   - Catégorisation des établissements par taille
   - Calcul des revenus basés sur les tarifs

3. **Agrégation** :
   - Pré-calcul des agrégats pour les requêtes fréquentes
   - Création des clés de substitution (surrogate keys)

### Chargement (Load)
- Mode : Chargement incrémental (seulement nouvelles données)
- Stratégie : SCD Type 1 (écrasement) pour les dimensions simples
- Stratégie : SCD Type 2 (historisation) pour D_PATIENT si nécessaire

## 7. Avantages du Modèle

- **Performance** : Requêtes analytiques rapides grâce aux agrégations pré-calculées
- **Simplicité** : Schéma en étoile facile à comprendre et utiliser
- **Extensibilité** : Facile d'ajouter de nouvelles dimensions ou mesures
- **Analyse OLAP** : Supporte GROUP BY, ROLLUP, CUBE, PIVOT
- **Reporting** : Facilite la création de rapports et tableaux de bord

