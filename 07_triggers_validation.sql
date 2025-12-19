-- =====================================================
-- Script de Création des Triggers et Contraintes de Validation
-- Système de Gestion de Santé
-- =====================================================

-- =====================================================
-- TRIGGER 1: Vérification des conflits de rendez-vous pour un patient
-- Un patient ne peut avoir deux rendez-vous au même moment
-- =====================================================

-- Fonction de vérification
CREATE OR REPLACE FUNCTION check_patient_rendez_vous_conflict()
RETURNS TRIGGER AS $$
DECLARE
    conflict_count INT;
BEGIN
    -- Vérifier s'il existe un rendez-vous qui chevauche avec le nouveau
    SELECT COUNT(*) INTO conflict_count
    FROM RENDEZ_VOUS
    WHERE id_patient = NEW.id_patient
      AND id_rendez_vous != COALESCE(NEW.id_rendez_vous, -1)
      AND statut NOT IN ('Annulé')
      AND (
          -- Le nouveau rendez-vous commence pendant un autre
          (NEW.date_heure >= date_heure AND NEW.date_heure < date_heure + INTERVAL '1 minute' * duree)
          OR
          -- Le nouveau rendez-vous se termine pendant un autre
          (NEW.date_heure + INTERVAL '1 minute' * NEW.duree > date_heure 
           AND NEW.date_heure + INTERVAL '1 minute' * NEW.duree <= date_heure + INTERVAL '1 minute' * duree)
          OR
          -- Le nouveau rendez-vous englobe un autre
          (NEW.date_heure <= date_heure 
           AND NEW.date_heure + INTERVAL '1 minute' * NEW.duree >= date_heure + INTERVAL '1 minute' * duree)
      );
    
    IF conflict_count > 0 THEN
        RAISE EXCEPTION 'Le patient a déjà un rendez-vous à ce moment-là. Conflit détecté.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger avant INSERT ou UPDATE
CREATE TRIGGER trigger_check_patient_conflict
    BEFORE INSERT OR UPDATE ON RENDEZ_VOUS
    FOR EACH ROW
    EXECUTE FUNCTION check_patient_rendez_vous_conflict();

-- =====================================================
-- TRIGGER 2: Vérification des conflits de rendez-vous pour un professionnel
-- Un professionnel ne peut avoir deux rendez-vous simultanés
-- =====================================================

CREATE OR REPLACE FUNCTION check_professionnel_rendez_vous_conflict()
RETURNS TRIGGER AS $$
DECLARE
    conflict_count INT;
BEGIN
    SELECT COUNT(*) INTO conflict_count
    FROM RENDEZ_VOUS
    WHERE id_professionnel = NEW.id_professionnel
      AND id_rendez_vous != COALESCE(NEW.id_rendez_vous, -1)
      AND statut NOT IN ('Annulé')
      AND (
          (NEW.date_heure >= date_heure AND NEW.date_heure < date_heure + INTERVAL '1 minute' * duree)
          OR
          (NEW.date_heure + INTERVAL '1 minute' * NEW.duree > date_heure 
           AND NEW.date_heure + INTERVAL '1 minute' * NEW.duree <= date_heure + INTERVAL '1 minute' * duree)
          OR
          (NEW.date_heure <= date_heure 
           AND NEW.date_heure + INTERVAL '1 minute' * NEW.duree >= date_heure + INTERVAL '1 minute' * duree)
      );
    
    IF conflict_count > 0 THEN
        RAISE EXCEPTION 'Le professionnel a déjà un rendez-vous à ce moment-là. Conflit détecté.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_professionnel_conflict
    BEFORE INSERT OR UPDATE ON RENDEZ_VOUS
    FOR EACH ROW
    EXECUTE FUNCTION check_professionnel_rendez_vous_conflict();

-- =====================================================
-- TRIGGER 3: Mise à jour automatique du statut des prescriptions expirées
-- =====================================================

CREATE OR REPLACE FUNCTION update_expired_prescriptions()
RETURNS TRIGGER AS $$
BEGIN
    -- Mettre à jour les prescriptions expirées
    UPDATE PRESCRIPTION
    SET statut = 'Expirée'
    WHERE statut = 'Active'
      AND date_validite IS NOT NULL
      AND date_validite < CURRENT_DATE;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger après mise à jour de la date (peut être appelé périodiquement)
CREATE TRIGGER trigger_update_expired_prescriptions
    AFTER INSERT OR UPDATE ON PRESCRIPTION
    FOR EACH STATEMENT
    EXECUTE FUNCTION update_expired_prescriptions();

-- =====================================================
-- TRIGGER 4: Validation de l'âge du patient
-- =====================================================

CREATE OR REPLACE FUNCTION validate_patient_age()
RETURNS TRIGGER AS $$
BEGIN
    -- Vérifier que la date de naissance est dans le passé
    IF NEW.date_naissance > CURRENT_DATE THEN
        RAISE EXCEPTION 'La date de naissance ne peut pas être dans le futur.';
    END IF;
    
    -- Vérifier que l'âge est raisonnable (moins de 150 ans)
    IF NEW.date_naissance < CURRENT_DATE - INTERVAL '150 years' THEN
        RAISE EXCEPTION 'La date de naissance semble invalide (plus de 150 ans).';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validate_patient_age
    BEFORE INSERT OR UPDATE ON PATIENT
    FOR EACH ROW
    EXECUTE FUNCTION validate_patient_age();

-- =====================================================
-- TRIGGER 5: Validation de la date de rendez-vous
-- =====================================================

CREATE OR REPLACE FUNCTION validate_rendez_vous_date()
RETURNS TRIGGER AS $$
BEGIN
    -- Pour les nouveaux rendez-vous, la date doit être dans le futur
    -- (sauf pour les rendez-vous historiques déjà terminés)
    IF NEW.statut IN ('Planifié', 'Confirmé') AND NEW.date_heure < CURRENT_TIMESTAMP THEN
        RAISE EXCEPTION 'Un rendez-vous planifié ou confirmé ne peut pas être dans le passé.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validate_rendez_vous_date
    BEFORE INSERT OR UPDATE ON RENDEZ_VOUS
    FOR EACH ROW
    EXECUTE FUNCTION validate_rendez_vous_date();

-- =====================================================
-- TRIGGER 6: Calcul automatique de la date de validité si non fournie
-- =====================================================

CREATE OR REPLACE FUNCTION set_default_prescription_validity()
RETURNS TRIGGER AS $$
BEGIN
    -- Si date_validite n'est pas fournie, la définir à 3 mois après la date de prescription
    IF NEW.date_validite IS NULL THEN
        NEW.date_validite := NEW.date_prescription + INTERVAL '3 months';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_set_default_validity
    BEFORE INSERT ON PRESCRIPTION
    FOR EACH ROW
    EXECUTE FUNCTION set_default_prescription_validity();

-- =====================================================
-- TRIGGER 7: Mise à jour automatique du statut des analyses terminées
-- =====================================================

CREATE OR REPLACE FUNCTION update_analyse_status()
RETURNS TRIGGER AS $$
BEGIN
    -- Si un résultat est fourni, l'analyse est terminée
    IF NEW.resultat IS NOT NULL AND NEW.resultat != '' THEN
        NEW.statut := 'Terminé';
    END IF;
    
    -- Si une date d'analyse est fournie mais pas de résultat, l'analyse est en cours
    IF NEW.date_analyse IS NOT NULL AND (NEW.resultat IS NULL OR NEW.resultat = '') THEN
        NEW.statut := 'En cours';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_update_analyse_status
    BEFORE INSERT OR UPDATE ON ANALYSE
    FOR EACH ROW
    EXECUTE FUNCTION update_analyse_status();

-- =====================================================
-- TRIGGER 8: Audit - Log des modifications de rendez-vous
-- =====================================================

-- Table d'audit (optionnelle)
CREATE TABLE IF NOT EXISTS AUDIT_RENDEZ_VOUS (
    id_audit SERIAL PRIMARY KEY,
    id_rendez_vous INT,
    action VARCHAR(20), -- INSERT, UPDATE, DELETE
    ancien_statut VARCHAR(20),
    nouveau_statut VARCHAR(20),
    date_modification TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    utilisateur VARCHAR(100)
);

CREATE OR REPLACE FUNCTION log_rendez_vous_changes()
RETURNS TRIGGER AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO AUDIT_RENDEZ_VOUS (id_rendez_vous, action, ancien_statut, nouveau_statut)
        VALUES (NEW.id_rendez_vous, 'UPDATE', OLD.statut, NEW.statut);
        RETURN NEW;
    ELSIF TG_OP = 'INSERT' THEN
        INSERT INTO AUDIT_RENDEZ_VOUS (id_rendez_vous, action, nouveau_statut)
        VALUES (NEW.id_rendez_vous, 'INSERT', NEW.statut);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO AUDIT_RENDEZ_VOUS (id_rendez_vous, action, ancien_statut)
        VALUES (OLD.id_rendez_vous, 'DELETE', OLD.statut);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_audit_rendez_vous
    AFTER INSERT OR UPDATE OR DELETE ON RENDEZ_VOUS
    FOR EACH ROW
    EXECUTE FUNCTION log_rendez_vous_changes();

-- =====================================================
-- TRIGGER 9: Vérification de la cohérence des dates de prescription
-- =====================================================

CREATE OR REPLACE FUNCTION validate_prescription_dates()
RETURNS TRIGGER AS $$
BEGIN
    -- La date de validité doit être après la date de prescription
    IF NEW.date_validite IS NOT NULL AND NEW.date_validite < NEW.date_prescription THEN
        RAISE EXCEPTION 'La date de validité ne peut pas être antérieure à la date de prescription.';
    END IF;
    
    -- La date de prescription ne peut pas être dans le futur
    IF NEW.date_prescription > CURRENT_DATE THEN
        RAISE EXCEPTION 'La date de prescription ne peut pas être dans le futur.';
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_validate_prescription_dates
    BEFORE INSERT OR UPDATE ON PRESCRIPTION
    FOR EACH ROW
    EXECUTE FUNCTION validate_prescription_dates();

-- =====================================================
-- TRIGGER 10: Vérification de la capacité de l'établissement
-- =====================================================

CREATE OR REPLACE FUNCTION check_etablissement_capacity()
RETURNS TRIGGER AS $$
DECLARE
    current_capacity INT;
    max_capacity INT;
BEGIN
    -- Compter les rendez-vous actifs à la même heure dans l'établissement
    SELECT COUNT(*) INTO current_capacity
    FROM RENDEZ_VOUS
    WHERE id_etablissement = NEW.id_etablissement
      AND statut NOT IN ('Annulé')
      AND (
          (NEW.date_heure >= date_heure AND NEW.date_heure < date_heure + INTERVAL '1 minute' * duree)
          OR
          (NEW.date_heure + INTERVAL '1 minute' * NEW.duree > date_heure 
           AND NEW.date_heure + INTERVAL '1 minute' * NEW.duree <= date_heure + INTERVAL '1 minute' * duree)
      );
    
    -- Récupérer la capacité maximale
    SELECT capacite INTO max_capacity
    FROM ETABLISSEMENT
    WHERE id_etablissement = NEW.id_etablissement;
    
    -- Vérifier si la capacité est dépassée (avec une marge de 10%)
    IF current_capacity >= max_capacity * 0.9 THEN
        RAISE WARNING 'Attention: La capacité de l''établissement est presque atteinte (%.1f%%)', 
            (current_capacity::FLOAT / max_capacity * 100);
    END IF;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_capacity
    BEFORE INSERT OR UPDATE ON RENDEZ_VOUS
    FOR EACH ROW
    EXECUTE FUNCTION check_etablissement_capacity();

-- =====================================================
-- Vérification des triggers créés
-- =====================================================
SELECT 
    trigger_name,
    event_object_table,
    event_manipulation,
    action_statement
FROM information_schema.triggers
WHERE trigger_schema = 'public'
ORDER BY event_object_table, trigger_name;

