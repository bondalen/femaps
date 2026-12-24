-- 026_org_cti_integrity.sql
-- P3: синхронизация org.frm_*/trm_* ← create/end; Reor* считать read-only для новых записей.
-- Не DROP org_reor_* / deferred Reor-триггеров (P6 позже).
-- note-26-1210-org-cti-migration.md §6, §10D

BEGIN;

CREATE OR REPLACE FUNCTION org.trg_cti_sync_org_life_from_create()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_frm TEXT;
    v_date DATE;
BEGIN
    CASE TG_TABLE_NAME
        WHEN 'org_create_simple' THEN
            v_frm := '1.0'; v_date := NEW.event_date;
        WHEN 'org_create_convert' THEN
            v_frm := '2.1'; v_date := NEW.event_date;
        WHEN 'org_create_merge' THEN
            v_frm := '2.2'; v_date := NEW.event_date;
        WHEN 'org_create_divis' THEN
            v_frm := '2.3'; v_date := NEW.event_date;
        WHEN 'org_create_separ' THEN
            v_frm := '2.4'; v_date := NEW.event_date;
        WHEN 'org_create_divis_acqu' THEN
            v_frm := '2.6'; v_date := NEW.date_spun;
        WHEN 'org_create_separ_acqu' THEN
            v_frm := '2.7'; v_date := NEW.date_spun;
        WHEN 'org_create_divis_merg' THEN
            v_frm := '2.8'; v_date := NEW.date_spun;
        WHEN 'org_create_separ_merg' THEN
            v_frm := '2.9'; v_date := NEW.date_spun;
        ELSE
            RAISE EXCEPTION 'trg_cti_sync_org_life_from_create: unknown table %', TG_TABLE_NAME;
    END CASE;

    UPDATE org.org o
    SET frm_method = v_frm,
        frm_date   = v_date
    WHERE o.id = NEW.org_id
      AND (o.frm_method IS DISTINCT FROM v_frm OR o.frm_date IS DISTINCT FROM v_date);

    -- для temp: закрытие пакета
    IF TG_TABLE_NAME IN (
        'org_create_divis_acqu', 'org_create_separ_acqu',
        'org_create_divis_merg', 'org_create_separ_merg'
    ) THEN
        UPDATE org.org o
        SET trm_method = CASE TG_TABLE_NAME
                WHEN 'org_create_divis_acqu' THEN '2.6.2'
                WHEN 'org_create_separ_acqu' THEN '2.7.0'
                WHEN 'org_create_divis_merg' THEN '2.8.2'
                WHEN 'org_create_separ_merg' THEN '2.9.0'
            END,
            trm_date = NEW.date_absorbed
        WHERE o.id = NEW.org_id
          AND NEW.date_absorbed IS NOT NULL
          AND (
              o.trm_date IS DISTINCT FROM NEW.date_absorbed
              OR o.trm_method IS DISTINCT FROM CASE TG_TABLE_NAME
                  WHEN 'org_create_divis_acqu' THEN '2.6.2'
                  WHEN 'org_create_separ_acqu' THEN '2.7.0'
                  WHEN 'org_create_divis_merg' THEN '2.8.2'
                  WHEN 'org_create_separ_merg' THEN '2.9.0'
              END
          );
    END IF;

    RETURN NEW;
END;
$$;

CREATE OR REPLACE FUNCTION org.trg_cti_sync_org_life_from_end()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    v_trm TEXT;
BEGIN
    CASE TG_TABLE_NAME
        WHEN 'org_end_simple' THEN v_trm := '0.0.0';
        WHEN 'org_end_convert' THEN v_trm := '2.1.0';
        WHEN 'org_end_merge' THEN v_trm := '2.2.0';
        WHEN 'org_end_divis' THEN
            -- 2.3.0 обычное. 2.6.1 / 2.8.1 оставляем, если уже стояли (мать пакета)
            SELECT CASE
                WHEN o.trm_method IN ('2.6.1', '2.8.1') THEN o.trm_method
                ELSE '2.3.0'
            END
            INTO v_trm
            FROM org.org o WHERE o.id = NEW.org_id;
            IF v_trm IS NULL THEN v_trm := '2.3.0'; END IF;
        WHEN 'org_end_acqui' THEN v_trm := '2.5.0';
        ELSE
            RAISE EXCEPTION 'trg_cti_sync_org_life_from_end: unknown table %', TG_TABLE_NAME;
    END CASE;

    UPDATE org.org o
    SET trm_method = v_trm,
        trm_date   = NEW.event_date
    WHERE o.id = NEW.org_id
      AND (o.trm_method IS DISTINCT FROM v_trm OR o.trm_date IS DISTINCT FROM NEW.event_date);

    RETURN NEW;
END;
$$;

COMMENT ON FUNCTION org.trg_cti_sync_org_life_from_create() IS
    'P3 CTI: зеркалирует create → org.frm_* (+ temp trm при date_absorbed).';
COMMENT ON FUNCTION org.trg_cti_sync_org_life_from_end() IS
    'P3 CTI: зеркалирует end → org.trm_*.';

-- Триггеры create
DROP TRIGGER IF EXISTS trg_cti_sync_create_simple ON org.org_create_simple;
CREATE TRIGGER trg_cti_sync_create_simple
    AFTER INSERT OR UPDATE ON org.org_create_simple
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_separ ON org.org_create_separ;
CREATE TRIGGER trg_cti_sync_create_separ
    AFTER INSERT OR UPDATE ON org.org_create_separ
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_divis ON org.org_create_divis;
CREATE TRIGGER trg_cti_sync_create_divis
    AFTER INSERT OR UPDATE ON org.org_create_divis
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_merge ON org.org_create_merge;
CREATE TRIGGER trg_cti_sync_create_merge
    AFTER INSERT OR UPDATE ON org.org_create_merge
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_convert ON org.org_create_convert;
CREATE TRIGGER trg_cti_sync_create_convert
    AFTER INSERT OR UPDATE ON org.org_create_convert
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_divis_acqu ON org.org_create_divis_acqu;
CREATE TRIGGER trg_cti_sync_create_divis_acqu
    AFTER INSERT OR UPDATE ON org.org_create_divis_acqu
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_separ_acqu ON org.org_create_separ_acqu;
CREATE TRIGGER trg_cti_sync_create_separ_acqu
    AFTER INSERT OR UPDATE ON org.org_create_separ_acqu
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_divis_merg ON org.org_create_divis_merg;
CREATE TRIGGER trg_cti_sync_create_divis_merg
    AFTER INSERT OR UPDATE ON org.org_create_divis_merg
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

DROP TRIGGER IF EXISTS trg_cti_sync_create_separ_merg ON org.org_create_separ_merg;
CREATE TRIGGER trg_cti_sync_create_separ_merg
    AFTER INSERT OR UPDATE ON org.org_create_separ_merg
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_create();

-- Триггеры end
DROP TRIGGER IF EXISTS trg_cti_sync_end_simple ON org.org_end_simple;
CREATE TRIGGER trg_cti_sync_end_simple
    AFTER INSERT OR UPDATE ON org.org_end_simple
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_end();

DROP TRIGGER IF EXISTS trg_cti_sync_end_acqui ON org.org_end_acqui;
CREATE TRIGGER trg_cti_sync_end_acqui
    AFTER INSERT OR UPDATE ON org.org_end_acqui
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_end();

DROP TRIGGER IF EXISTS trg_cti_sync_end_divis ON org.org_end_divis;
CREATE TRIGGER trg_cti_sync_end_divis
    AFTER INSERT OR UPDATE ON org.org_end_divis
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_end();

DROP TRIGGER IF EXISTS trg_cti_sync_end_merge ON org.org_end_merge;
CREATE TRIGGER trg_cti_sync_end_merge
    AFTER INSERT OR UPDATE ON org.org_end_merge
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_end();

DROP TRIGGER IF EXISTS trg_cti_sync_end_convert ON org.org_end_convert;
CREATE TRIGGER trg_cti_sync_end_convert
    AFTER INSERT OR UPDATE ON org.org_end_convert
    FOR EACH ROW EXECUTE FUNCTION org.trg_cti_sync_org_life_from_end();

COMMENT ON TABLE org.org_reor_acqui IS
    'LEGACY read-only после CTI backfill (025). Канон записи: org_end_acqui. DROP — P6.';
COMMENT ON TABLE org.org_reor_separ IS
    'LEGACY read-only после CTI backfill (025). Канон записи: org_create_separ. DROP — P6.';
COMMENT ON TABLE org.org_reor_divis_acqu IS
    'LEGACY read-only после CTI backfill (025). Канон записи: org_create_divis_acqu. DROP — P6.';

COMMIT;
