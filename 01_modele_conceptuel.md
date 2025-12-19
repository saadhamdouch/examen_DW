# Modèle Conceptuel - Système de Gestion de Santé

## 1. Diagramme EER (Entité-Association Étendue)

### Entités Principales

#### Patient
- **Attributs** :
  - `id_patient` (PK) : Identifiant unique
  - `nom` : Nom du patient
  - `prenom` : Prénom du patient
  - `date_naissance` : Date de naissance
  - `sexe` : M/F/Autre
  - `adresse` : Adresse complète
  - `telephone` : Numéro de téléphone
  - `email` : Adresse email
  - `numero_secu` : Numéro de sécurité sociale (UNIQUE)
  - `date_creation` : Date d'inscription

#### Professionnel de Santé
- **Attributs** :
  - `id_professionnel` (PK) : Identifiant unique
  - `nom` : Nom
  - `prenom` : Prénom
  - `specialite` : Spécialité médicale
  - `numero_rpps` : Numéro RPPS (UNIQUE)
  - `telephone` : Téléphone
  - `email` : Email
  - `date_embauche` : Date d'embauche

#### Établissement
- **Attributs** :
  - `id_etablissement` (PK) : Identifiant unique
  - `nom` : Nom de l'établissement
  - `type` : Type (Hôpital, Clinique, Cabinet, Laboratoire)
  - `adresse` : Adresse complète
  - `telephone` : Téléphone
  - `email` : Email
  - `capacite` : Capacité d'accueil

#### Rendez-vous
- **Attributs** :
  - `id_rendez_vous` (PK) : Identifiant unique
  - `id_patient` (FK) : Référence au patient
  - `id_professionnel` (FK) : Référence au professionnel
  - `id_etablissement` (FK) : Référence à l'établissement
  - `id_type_soin` (FK) : Type de soin
  - `date_heure` : Date et heure du rendez-vous
  - `duree` : Durée en minutes
  - `statut` : Statut (Planifié, Confirmé, Annulé, Terminé)
  - `notes` : Notes additionnelles
  - `date_creation` : Date de création

#### Type de Soin
- **Attributs** :
  - `id_type_soin` (PK) : Identifiant unique
  - `libelle` : Libellé du type de soin
  - `description` : Description
  - `duree_moyenne` : Durée moyenne en minutes
  - `tarif` : Tarif standard

#### Prescription
- **Attributs** :
  - `id_prescription` (PK) : Identifiant unique
  - `id_rendez_vous` (FK) : Référence au rendez-vous
  - `id_professionnel` (FK) : Professionnel prescripteur
  - `date_prescription` : Date de prescription
  - `date_validite` : Date de validité
  - `statut` : Statut (Active, Expirée, Annulée)

#### Medicament
- **Attributs** :
  - `id_medicament` (PK) : Identifiant unique
  - `nom_commercial` : Nom commercial
  - `principe_actif` : Principe actif
  - `dosage` : Dosage
  - `forme` : Forme (Comprimé, Sirop, etc.)
  - `code_cip` : Code CIP (UNIQUE)

#### Prescription_Medicament (Table d'association)
- **Attributs** :
  - `id_prescription` (FK, PK)
  - `id_medicament` (FK, PK)
  - `quantite` : Quantité prescrite
  - `posologie` : Posologie

#### Laboratoire
- **Attributs** :
  - `id_laboratoire` (PK) : Identifiant unique
  - `nom` : Nom du laboratoire
  - `adresse` : Adresse
  - `telephone` : Téléphone
  - `type_analyses` : Types d'analyses proposées

#### Analyse
- **Attributs** :
  - `id_analyse` (PK) : Identifiant unique
  - `id_prescription` (FK) : Référence à la prescription
  - `id_laboratoire` (FK) : Référence au laboratoire
  - `type_analyse` : Type d'analyse
  - `date_analyse` : Date de réalisation
  - `resultat` : Résultat
  - `statut` : Statut (En attente, En cours, Terminé)

### Associations et Cardinalités

1. **Patient** ↔ **Rendez-vous** : 1-N (Un patient peut avoir plusieurs rendez-vous)
2. **Professionnel** ↔ **Rendez-vous** : 1-N (Un professionnel peut avoir plusieurs rendez-vous)
3. **Établissement** ↔ **Rendez-vous** : 1-N (Un établissement peut avoir plusieurs rendez-vous)
4. **Type de Soin** ↔ **Rendez-vous** : 1-N (Un type de soin peut être associé à plusieurs rendez-vous)
5. **Rendez-vous** ↔ **Prescription** : 1-N (Un rendez-vous peut générer plusieurs prescriptions)
6. **Professionnel** ↔ **Prescription** : 1-N (Un professionnel peut prescrire plusieurs fois)
7. **Prescription** ↔ **Medicament** : N-N (Une prescription peut contenir plusieurs médicaments)
8. **Prescription** ↔ **Analyse** : 1-N (Une prescription peut générer plusieurs analyses)
9. **Laboratoire** ↔ **Analyse** : 1-N (Un laboratoire peut réaliser plusieurs analyses)

### Spécificités EER

- **Héritage** : Établissement peut être spécialisé en Hôpital, Clinique, Cabinet, Laboratoire
- **Contraintes** : 
  - Un patient ne peut avoir deux rendez-vous au même moment
  - Un professionnel ne peut avoir deux rendez-vous simultanés
  - Date de naissance doit être dans le passé
  - Date de rendez-vous doit être dans le futur (sauf pour historique)

## 2. Modèle Relationnel

### Tables Normalisées (3NF)

#### Table: PATIENT
```
PATIENT (
  id_patient INT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  date_naissance DATE NOT NULL,
  sexe CHAR(1) CHECK (sexe IN ('M', 'F', 'A')),
  adresse VARCHAR(255),
  telephone VARCHAR(20),
  email VARCHAR(100),
  numero_secu VARCHAR(15) UNIQUE NOT NULL,
  date_creation DATE DEFAULT CURRENT_DATE
)
```

#### Table: PROFESSIONNEL
```
PROFESSIONNEL (
  id_professionnel INT PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100) NOT NULL,
  specialite VARCHAR(100) NOT NULL,
  numero_rpps VARCHAR(20) UNIQUE NOT NULL,
  telephone VARCHAR(20),
  email VARCHAR(100),
  date_embauche DATE
)
```

#### Table: ETABLISSEMENT
```
ETABLISSEMENT (
  id_etablissement INT PRIMARY KEY,
  nom VARCHAR(200) NOT NULL,
  type VARCHAR(50) CHECK (type IN ('Hôpital', 'Clinique', 'Cabinet', 'Laboratoire')),
  adresse VARCHAR(255),
  telephone VARCHAR(20),
  email VARCHAR(100),
  capacite INT CHECK (capacite > 0)
)
```

#### Table: TYPE_SOIN
```
TYPE_SOIN (
  id_type_soin INT PRIMARY KEY,
  libelle VARCHAR(100) NOT NULL,
  description TEXT,
  duree_moyenne INT CHECK (duree_moyenne > 0),
  tarif DECIMAL(10,2) CHECK (tarif >= 0)
)
```

#### Table: RENDEZ_VOUS
```
RENDEZ_VOUS (
  id_rendez_vous INT PRIMARY KEY,
  id_patient INT NOT NULL,
  id_professionnel INT NOT NULL,
  id_etablissement INT NOT NULL,
  id_type_soin INT NOT NULL,
  date_heure TIMESTAMP NOT NULL,
  duree INT CHECK (duree > 0),
  statut VARCHAR(20) CHECK (statut IN ('Planifié', 'Confirmé', 'Annulé', 'Terminé')),
  notes TEXT,
  date_creation TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (id_patient) REFERENCES PATIENT(id_patient),
  FOREIGN KEY (id_professionnel) REFERENCES PROFESSIONNEL(id_professionnel),
  FOREIGN KEY (id_etablissement) REFERENCES ETABLISSEMENT(id_etablissement),
  FOREIGN KEY (id_type_soin) REFERENCES TYPE_SOIN(id_type_soin)
)
```

#### Table: PRESCRIPTION
```
PRESCRIPTION (
  id_prescription INT PRIMARY KEY,
  id_rendez_vous INT,
  id_professionnel INT NOT NULL,
  date_prescription DATE NOT NULL,
  date_validite DATE,
  statut VARCHAR(20) CHECK (statut IN ('Active', 'Expirée', 'Annulée')),
  FOREIGN KEY (id_rendez_vous) REFERENCES RENDEZ_VOUS(id_rendez_vous),
  FOREIGN KEY (id_professionnel) REFERENCES PROFESSIONNEL(id_professionnel)
)
```

#### Table: MEDICAMENT
```
MEDICAMENT (
  id_medicament INT PRIMARY KEY,
  nom_commercial VARCHAR(200) NOT NULL,
  principe_actif VARCHAR(200),
  dosage VARCHAR(50),
  forme VARCHAR(50),
  code_cip VARCHAR(20) UNIQUE NOT NULL
)
```

#### Table: PRESCRIPTION_MEDICAMENT
```
PRESCRIPTION_MEDICAMENT (
  id_prescription INT,
  id_medicament INT,
  quantite INT CHECK (quantite > 0),
  posologie TEXT,
  PRIMARY KEY (id_prescription, id_medicament),
  FOREIGN KEY (id_prescription) REFERENCES PRESCRIPTION(id_prescription),
  FOREIGN KEY (id_medicament) REFERENCES MEDICAMENT(id_medicament)
)
```

#### Table: LABORATOIRE
```
LABORATOIRE (
  id_laboratoire INT PRIMARY KEY,
  nom VARCHAR(200) NOT NULL,
  adresse VARCHAR(255),
  telephone VARCHAR(20),
  type_analyses VARCHAR(255)
)
```

#### Table: ANALYSE
```
ANALYSE (
  id_analyse INT PRIMARY KEY,
  id_prescription INT,
  id_laboratoire INT NOT NULL,
  type_analyse VARCHAR(100) NOT NULL,
  date_analyse DATE,
  resultat TEXT,
  statut VARCHAR(20) CHECK (statut IN ('En attente', 'En cours', 'Terminé')),
  FOREIGN KEY (id_prescription) REFERENCES PRESCRIPTION(id_prescription),
  FOREIGN KEY (id_laboratoire) REFERENCES LABORATOIRE(id_laboratoire)
)
```

## 3. Justification des Choix

- **Normalisation 3NF** : Élimination des redondances, séparation des entités
- **Contraintes CHECK** : Validation des données au niveau base
- **Clés étrangères** : Intégrité référentielle
- **Index** : Performance sur les recherches fréquentes (date_heure, id_patient, etc.)
- **Extensibilité** : Structure modulaire permettant l'ajout de nouveaux acteurs

