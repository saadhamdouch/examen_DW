# Diagrammes Mermaid - Système de Gestion de Santé

Ce fichier contient tous les diagrammes au format Mermaid pour la documentation du projet.

## 1. Diagramme EER (Entité-Association Étendue)

```mermaid
erDiagram
    PATIENT ||--o{ RENDEZ_VOUS : "a"
    PROFESSIONNEL ||--o{ RENDEZ_VOUS : "effectue"
    ETABLISSEMENT ||--o{ RENDEZ_VOUS : "accueille"
    TYPE_SOIN ||--o{ RENDEZ_VOUS : "de type"
    RENDEZ_VOUS ||--o| PRESCRIPTION : "génère"
    PROFESSIONNEL ||--o{ PRESCRIPTION : "prescrit"
    PRESCRIPTION ||--o{ PRESCRIPTION_MEDICAMENT : "contient"
    MEDICAMENT ||--o{ PRESCRIPTION_MEDICAMENT : "prescrit dans"
    PRESCRIPTION ||--o{ ANALYSE : "demande"
    LABORATOIRE ||--o{ ANALYSE : "réalise"

    PATIENT {
        int id_patient PK
        string nom
        string prenom
        date date_naissance
        char sexe
        string adresse
        string telephone
        string email
        string numero_secu UK
        date date_creation
    }

    PROFESSIONNEL {
        int id_professionnel PK
        string nom
        string prenom
        string specialite
        string numero_rpps UK
        string telephone
        string email
        date date_embauche
    }

    ETABLISSEMENT {
        int id_etablissement PK
        string nom
        string type
        string adresse
        string telephone
        string email
        int capacite
    }

    TYPE_SOIN {
        int id_type_soin PK
        string libelle
        text description
        int duree_moyenne
        decimal tarif
    }

    RENDEZ_VOUS {
        int id_rendez_vous PK
        int id_patient FK
        int id_professionnel FK
        int id_etablissement FK
        int id_type_soin FK
        timestamp date_heure
        int duree
        string statut
        text notes
        timestamp date_creation
    }

    PRESCRIPTION {
        int id_prescription PK
        int id_rendez_vous FK
        int id_professionnel FK
        date date_prescription
        date date_validite
        string statut
    }

    MEDICAMENT {
        int id_medicament PK
        string nom_commercial
        string principe_actif
        string dosage
        string forme
        string code_cip UK
    }

    PRESCRIPTION_MEDICAMENT {
        int id_prescription PK,FK
        int id_medicament PK,FK
        int quantite
        text posologie
    }

    LABORATOIRE {
        int id_laboratoire PK
        string nom
        string adresse
        string telephone
        string type_analyses
    }

    ANALYSE {
        int id_analyse PK
        int id_prescription FK
        int id_laboratoire FK
        string type_analyse
        date date_analyse
        text resultat
        string statut
    }
```

## 2. Schéma Relationnel Simplifié

```mermaid
erDiagram
    PATIENT ||--o{ RENDEZ_VOUS : "1-N"
    PROFESSIONNEL ||--o{ RENDEZ_VOUS : "1-N"
    ETABLISSEMENT ||--o{ RENDEZ_VOUS : "1-N"
    TYPE_SOIN ||--o{ RENDEZ_VOUS : "1-N"
    RENDEZ_VOUS ||--o| PRESCRIPTION : "1-N"
    PRESCRIPTION }o--o{ MEDICAMENT : "N-N"
    PRESCRIPTION ||--o{ ANALYSE : "1-N"
    LABORATOIRE ||--o{ ANALYSE : "1-N"
```

## 3. Modèle Multidimensionnel - Schéma en Étoile

```mermaid
erDiagram
    F_RENDEZ_VOUS }o--|| D_TEMPS : "fait référence"
    F_RENDEZ_VOUS }o--|| D_PATIENT : "fait référence"
    F_RENDEZ_VOUS }o--|| D_PROFESSIONNEL : "fait référence"
    F_RENDEZ_VOUS }o--|| D_ETABLISSEMENT : "fait référence"
    F_RENDEZ_VOUS }o--|| D_TYPE_SOIN : "fait référence"
    F_RENDEZ_VOUS }o--|| D_GEOGRAPHIE : "fait référence"

    F_RENDEZ_VOUS {
        int id_fait PK
        int id_temps FK
        int id_patient_dw FK
        int id_professionnel_dw FK
        int id_etablissement_dw FK
        int id_type_soin_dw FK
        int id_geographie FK
        int nb_rendez_vous
        int duree_minutes
        decimal revenus
        boolean est_annule
        boolean est_termine
    }

    D_TEMPS {
        int id_temps PK
        date date_complete
        int jour
        int mois
        int trimestre
        int semestre
        int annee
        string jour_semaine
        boolean est_weekend
        boolean est_ferie
    }

    D_PATIENT {
        int id_patient_dw PK
        int id_patient_source
        string nom
        string prenom
        int age
        string tranche_age
        char sexe
        string ville
        string departement
        string region
    }

    D_PROFESSIONNEL {
        int id_professionnel_dw PK
        int id_professionnel_source
        string nom
        string prenom
        string specialite
        int anciennete_annees
        string tranche_anciennete
    }

    D_ETABLISSEMENT {
        int id_etablissement_dw PK
        int id_etablissement_source
        string nom
        string type
        string ville
        string departement
        string region
        int capacite
        string taille_categorie
    }

    D_TYPE_SOIN {
        int id_type_soin_dw PK
        int id_type_soin_source
        string libelle
        string categorie
        int duree_moyenne
        decimal tarif
        string tranche_tarif
    }

    D_GEOGRAPHIE {
        int id_geographie PK
        string ville
        string departement
        string region
        string code_postal
    }
```

## 4. Diagramme de Flux ETL

```mermaid
flowchart TD
    A[Base de Données Opérationnelle] --> B[Extraction]
    B --> C[Transformation]
    C --> D[Nettoyage des données]
    D --> E[Enrichissement]
    E --> F[Calcul des agrégats]
    F --> G[Génération des clés de substitution]
    G --> H[Chargement dans le DW]
    H --> I[Data Warehouse]
    
    C --> C1[Validation des données]
    C --> C2[Gestion des valeurs nulles]
    C --> C3[Normalisation des formats]
    
    E --> E1[Calcul tranches d'âge]
    E --> E2[Calcul ancienneté]
    E --> E3[Catégorisation établissements]
    E --> E4[Calcul revenus]
```

## 5. Architecture du Système

```mermaid
graph TB
    subgraph "Base de Données Opérationnelle"
        A1[PATIENT]
        A2[PROFESSIONNEL]
        A3[ETABLISSEMENT]
        A4[RENDEZ_VOUS]
        A5[PRESCRIPTION]
        A6[MEDICAMENT]
        A7[ANALYSE]
    end
    
    subgraph "Processus ETL"
        B1[Extraction]
        B2[Transformation]
        B3[Chargement]
    end
    
    subgraph "Data Warehouse"
        C1[D_TEMPS]
        C2[D_PATIENT]
        C3[D_PROFESSIONNEL]
        C4[D_ETABLISSEMENT]
        C5[D_TYPE_SOIN]
        C6[D_GEOGRAPHIE]
        C7[F_RENDEZ_VOUS]
        C8[F_PRESCRIPTION]
    end
    
    subgraph "Couche Analytique"
        D1[Requêtes OLAP]
        D2[Rapports]
        D3[Tableaux de bord]
    end
    
    A1 --> B1
    A2 --> B1
    A3 --> B1
    A4 --> B1
    A5 --> B1
    A6 --> B1
    A7 --> B1
    
    B1 --> B2
    B2 --> B3
    
    B3 --> C1
    B3 --> C2
    B3 --> C3
    B3 --> C4
    B3 --> C5
    B3 --> C6
    B3 --> C7
    B3 --> C8
    
    C1 --> D1
    C2 --> D1
    C3 --> D1
    C4 --> D1
    C5 --> D1
    C6 --> D1
    C7 --> D1
    C8 --> D1
    
    D1 --> D2
    D1 --> D3
```

## 6. Hiérarchie Temporelle

```mermaid
graph TD
    A[Année] --> B[Semestre]
    B --> C[Trimestre]
    C --> D[Mois]
    D --> E[Jour]
    
    A1[2024] --> B1[S1]
    A1 --> B2[S2]
    B1 --> C1[T1]
    B1 --> C2[T2]
    B2 --> C3[T3]
    B2 --> C4[T4]
    C1 --> D1[Janvier]
    C1 --> D2[Février]
    C1 --> D3[Mars]
```

## 7. Processus de Validation des Rendez-vous

```mermaid
flowchart TD
    A[Nouveau Rendez-vous] --> B{Vérifier conflit patient}
    B -->|Conflit| C[Erreur: Patient occupé]
    B -->|OK| D{Vérifier conflit professionnel}
    D -->|Conflit| E[Erreur: Professionnel occupé]
    D -->|OK| F{Vérifier capacité établissement}
    F -->|Dépassée| G[Avertissement]
    F -->|OK| H{Vérifier date}
    H -->|Passé| I[Erreur: Date invalide]
    H -->|Futur| J[Insertion réussie]
    G --> H
```

## 8. Cycle de Vie d'un Rendez-vous

```mermaid
stateDiagram-v2
    [*] --> Planifié
    Planifié --> Confirmé
    Planifié --> Annulé
    Confirmé --> Terminé
    Confirmé --> Annulé
    Terminé --> [*]
    Annulé --> [*]
    
    note right of Planifié
        Rendez-vous créé
    end note
    
    note right of Confirmé
        Patient a confirmé
    end note
    
    note right of Terminé
        Rendez-vous effectué
    end note
```

## 9. Relations entre Dimensions et Fait

```mermaid
graph LR
    subgraph "Dimensions"
        D1[D_TEMPS]
        D2[D_PATIENT]
        D3[D_PROFESSIONNEL]
        D4[D_ETABLISSEMENT]
        D5[D_TYPE_SOIN]
        D6[D_GEOGRAPHIE]
    end
    
    subgraph "Table de Fait"
        F[F_RENDEZ_VOUS]
    end
    
    D1 --> F
    D2 --> F
    D3 --> F
    D4 --> F
    D5 --> F
    D6 --> F
```

## 10. Structure des Requêtes Analytiques

```mermaid
flowchart LR
    A[Requêtes de Base] --> B[Agrégations]
    B --> C[GROUP BY]
    C --> D[ROLLUP]
    C --> E[CUBE]
    C --> F[GROUPING SETS]
    D --> G[Analyse Hiérarchique]
    E --> H[Analyse Multidimensionnelle]
    F --> I[Analyse Flexible]
    G --> J[Rapports Finaux]
    H --> J
    I --> J
```

