-- 045_org_1952_cottbus_divis_merg.sql
-- План 0007 ★4.6.2.11: Котбус 1952 как слияние долей раздела.
-- Матери divis 24.07. Пакеты divis_merg 24.07. Котбус create_merge 25.07. ADR 005.
-- saxony_cottbus_1952: был separ_acqu (044), становится divis_merg.
-- brandenburg_cottbus_1952: доля провинции без своего org.
-- Источники merge не пишем: source только org_real, доли здесь temp.
-- saxony.trm остаётся 2.3.0: есть живые доли Дрезден/Лейпциг/Хемниц, зеркало org_reor_divis держит 2.3.0.
-- brandenburg_province.trm = 2.8.1: в узком срезе единственная доля уходит в пакет.
-- Требует: 013, 024–027, 037, 043. 044 мог быть applied. Идемпотентно.
-- Сначала функции 013/026: 2.2 без reor_merge, сохранение 2.8.1.

BEGIN;

CREATE OR REPLACE FUNCTION org.assert_org_reor_consistency(p_id BIGINT)
RETURNS void
LANGUAGE plpgsql
AS $$
DECLARE
    v_frm TEXT;
    v_trm TEXT;
BEGIN
    SELECT frm_method, trm_method INTO v_frm, v_trm
    FROM org.org WHERE id = p_id;
    IF NOT FOUND THEN
        RETURN;
    END IF;

    IF v_frm = '2.2' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_merge WHERE merged_id = p_id
    ) AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_merg WHERE merged_id = p_id
    ) AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ_merg WHERE merged_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.2 requires merge sources or *_merg packet', p_id;
    END IF;
    IF v_frm = '2.3' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis WHERE divided_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.3 requires org_reor_divis as divided', p_id;
    END IF;
    IF v_frm = '2.4' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ WHERE separated_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.4 requires org_reor_separ as separated', p_id;
    END IF;
    IF v_frm = '2.6' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_acqu WHERE divided_acqu_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.6 requires org_reor_divis_acqu as divided_acqu', p_id;
    END IF;
    IF v_frm = '2.7' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ_acqu WHERE separated_acqu_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.7 requires org_reor_separ_acqu as separated_acqu', p_id;
    END IF;
    IF v_frm = '2.8' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_merg WHERE divided_merg_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.8 requires org_reor_divis_merg as divided_merg', p_id;
    END IF;
    IF v_frm = '2.9' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ_merg WHERE separated_merg_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% frm_method=2.9 requires org_reor_separ_merg as separated_merg', p_id;
    END IF;

    IF v_trm = '2.2.0' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_merge WHERE mergerable_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.2.0 requires org_reor_merge as mergerable', p_id;
    END IF;
    IF v_trm = '2.3.0' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis WHERE divisible_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.3.0 requires org_reor_divis as divisible', p_id;
    END IF;
    IF v_trm = '2.5.0' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_acqui WHERE acquired_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.5.0 requires org_reor_acqui as acquired', p_id;
    END IF;
    IF v_trm = '2.6.1' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_acqu WHERE divisible_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.6.1 requires org_reor_divis_acqu as divisible', p_id;
    END IF;
    IF v_trm = '2.6.2' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_acqu WHERE divided_acqu_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.6.2 requires org_reor_divis_acqu as divided_acqu', p_id;
    END IF;
    IF v_trm = '2.7.0' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ_acqu WHERE separated_acqu_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.7.0 requires org_reor_separ_acqu as separated_acqu', p_id;
    END IF;
    IF v_trm = '2.8.1' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_merg WHERE divisible_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.8.1 requires org_reor_divis_merg as divisible', p_id;
    END IF;
    IF v_trm = '2.8.2' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_divis_merg WHERE divided_merg_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.8.2 requires org_reor_divis_merg as divided_merg', p_id;
    END IF;
    IF v_trm = '2.9.0' AND NOT EXISTS (
        SELECT 1 FROM org.org_reor_separ_merg WHERE separated_merg_id = p_id
    ) THEN
        RAISE EXCEPTION 'org.id=% trm_method=2.9.0 requires org_reor_separ_merg as separated_merg', p_id;
    END IF;

    IF EXISTS (SELECT 1 FROM org.org_reor_merge WHERE merged_id = p_id)
       AND v_frm IS DISTINCT FROM '2.2' THEN
        RAISE EXCEPTION 'org.id=% is merged but frm_method is %, expected 2.2', p_id, v_frm;
    END IF;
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

CREATE OR REPLACE VIEW org.org_life AS
SELECT
    o.id,
    o.code,
    o.kind,
    o.note,
    COALESCE(
        cs.event_date,
        csep.event_date,
        cd.event_date,
        cm.event_date,
        ccv.event_date,
        cda.date_spun,
        csa.date_spun,
        cdm.date_spun,
        csm.date_spun,
        o.frm_date
    ) AS frm_date,
    CASE
        WHEN cs.org_id IS NOT NULL THEN '1.0'
        WHEN ccv.org_id IS NOT NULL THEN '2.1'
        WHEN cm.org_id IS NOT NULL THEN '2.2'
        WHEN cd.org_id IS NOT NULL THEN '2.3'
        WHEN csep.org_id IS NOT NULL THEN '2.4'
        WHEN cda.org_id IS NOT NULL THEN '2.6'
        WHEN csa.org_id IS NOT NULL THEN '2.7'
        WHEN cdm.org_id IS NOT NULL THEN '2.8'
        WHEN csm.org_id IS NOT NULL THEN '2.9'
        ELSE o.frm_method
    END AS frm_method,
    COALESCE(
        es.event_date,
        ea.event_date,
        ed.event_date,
        em.event_date,
        ec.event_date,
        cda.date_absorbed,
        csa.date_absorbed,
        cdm.date_absorbed,
        csm.date_absorbed,
        o.trm_date
    ) AS trm_date,
    CASE
        WHEN es.org_id IS NOT NULL THEN '0.0.0'
        WHEN ec.org_id IS NOT NULL THEN '2.1.0'
        WHEN em.org_id IS NOT NULL THEN '2.2.0'
        WHEN ed.org_id IS NOT NULL THEN
            CASE WHEN o.trm_method IN ('2.6.1', '2.8.1') THEN o.trm_method ELSE '2.3.0' END
        WHEN ea.org_id IS NOT NULL THEN '2.5.0'
        WHEN cda.org_id IS NOT NULL AND cda.date_absorbed IS NOT NULL THEN '2.6.2'
        WHEN csa.org_id IS NOT NULL AND csa.date_absorbed IS NOT NULL THEN '2.7.0'
        WHEN cdm.org_id IS NOT NULL AND cdm.date_absorbed IS NOT NULL THEN '2.8.2'
        WHEN csm.org_id IS NOT NULL AND csm.date_absorbed IS NOT NULL THEN '2.9.0'
        ELSE o.trm_method
    END AS trm_method,
    r.create_type AS real_create_type,
    r.end_type AS real_end_type,
    t.create_type AS temp_create_type
FROM org.org o
LEFT JOIN org.org_real r ON r.org_id = o.id
LEFT JOIN org.org_temp t ON t.org_id = o.id
LEFT JOIN org.org_create_simple cs ON cs.org_id = o.id
LEFT JOIN org.org_create_separ csep ON csep.org_id = o.id
LEFT JOIN org.org_create_divis cd ON cd.org_id = o.id
LEFT JOIN org.org_create_merge cm ON cm.org_id = o.id
LEFT JOIN org.org_create_convert ccv ON ccv.org_id = o.id
LEFT JOIN org.org_create_divis_acqu cda ON cda.org_id = o.id
LEFT JOIN org.org_create_separ_acqu csa ON csa.org_id = o.id
LEFT JOIN org.org_create_divis_merg cdm ON cdm.org_id = o.id
LEFT JOIN org.org_create_separ_merg csm ON csm.org_id = o.id
LEFT JOIN org.org_end_simple es ON es.org_id = o.id
LEFT JOIN org.org_end_acqui ea ON ea.org_id = o.id
LEFT JOIN org.org_end_divis ed ON ed.org_id = o.id
LEFT JOIN org.org_end_merge em ON em.org_id = o.id
LEFT JOIN org.org_end_convert ec ON ec.org_id = o.id;

GRANT SELECT ON org.org_life TO maps_ro;

DELETE FROM org.org_reor_separ_acqu r
USING org.org p
WHERE r.separated_acqu_id = p.id
  AND p.code = 'saxony_cottbus_1952';

DELETE FROM org.org_create_separ_acqu a
USING org.org p
WHERE a.org_id = p.id
  AND p.code = 'saxony_cottbus_1952';

DELETE FROM org.org_reor_divis r
USING org.org c, org.org m
WHERE r.divided_id = c.id
  AND r.divisible_id = m.id
  AND c.code = 'bezirk_cottbus'
  AND m.code = 'brandenburg_province';

DELETE FROM org.org_create_divis d
USING org.org c
WHERE d.org_id = c.id
  AND c.code = 'bezirk_cottbus';

UPDATE org.org_real r
SET create_type = 'merge'
FROM org.org o
WHERE r.org_id = o.id
  AND o.code = 'bezirk_cottbus';

INSERT INTO org.org_create_merge (org_id, create_type, event_date)
SELECT o.id, 'merge', DATE '1952-07-25'
FROM org.org o
WHERE o.code = 'bezirk_cottbus'
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

UPDATE org.org o
SET note = 'Округ Котбус ГДР. create_merge 25.07.1952 из долей раздела saxony и brandenburg_province. 1990 не сеяли.',
    frm_method = '2.2',
    frm_date = DATE '1952-07-25'
WHERE o.code = 'bezirk_cottbus';

UPDATE org.org_temp t
SET create_type = 'divis_merg'
FROM org.org o
WHERE t.org_id = o.id
  AND o.code = 'saxony_cottbus_1952';

INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
VALUES
    ('saxony_cottbus_1952',
     'Пакет divis_merg: районы Хойерсверда и Вайсвассер из saxony в bezirk_cottbus. Жизнь 24.07.1952. Свои org у районов не заводили.',
     'temp', '2.8', DATE '1952-07-24', '2.8.2', DATE '1952-07-24'),
    ('brandenburg_cottbus_1952',
     'Пакет divis_merg: доля brandenburg_province в bezirk_cottbus. Жизнь 24.07.1952. Свой org у доли не заводили.',
     'temp', '2.8', DATE '1952-07-24', '2.8.2', DATE '1952-07-24')
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    kind       = EXCLUDED.kind,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date,
    trm_method = EXCLUDED.trm_method,
    trm_date   = EXCLUDED.trm_date;

INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code IN ('saxony_cottbus_1952', 'brandenburg_cottbus_1952')
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_temp (org_id, create_type)
SELECT o.id, 'divis_merg'
FROM org.org o
WHERE o.code IN ('saxony_cottbus_1952', 'brandenburg_cottbus_1952')
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type;

INSERT INTO org.org_create_divis_merg (
    org_id, create_type, divided_id, merged_id, date_spun, date_absorbed
)
SELECT p.id, 'divis_merg', m.id, c.id, DATE '1952-07-24', DATE '1952-07-24'
FROM (VALUES
    ('saxony_cottbus_1952', 'saxony'),
    ('brandenburg_cottbus_1952', 'brandenburg_province')
) AS v(packet_code, mother_code)
JOIN org.org p ON p.code = v.packet_code
JOIN org.org m ON m.code = v.mother_code
JOIN org.org c ON c.code = 'bezirk_cottbus'
ON CONFLICT (org_id) DO UPDATE
SET divided_id    = EXCLUDED.divided_id,
    merged_id     = EXCLUDED.merged_id,
    date_spun     = EXCLUDED.date_spun,
    date_absorbed = EXCLUDED.date_absorbed;

-- Смешанная мать после 046: живые доли Потсдам / Франкфурт держат 2.3.0.
DELETE FROM org.org_reor_divis_merg r
USING org.org m
WHERE r.divisible_id = m.id
  AND m.code = 'brandenburg_province';

UPDATE org.org o
SET trm_method = CASE
    WHEN EXISTS (
        SELECT 1 FROM org.org_create_divis d
        JOIN org.org m ON m.id = d.divided_id
        WHERE m.code = 'brandenburg_province'
    ) THEN '2.3.0'
    ELSE '2.8.1'
END
WHERE o.code = 'brandenburg_province';

INSERT INTO org.org_reor_divis_merg (
    divisible_id, divisible_trm, divided_merg_id, divided_merg_frm, divided_merg_trm, merged_id, merged_frm
)
SELECT m.id, m.trm_method, p.id, '2.8', '2.8.2', c.id, '2.2'
FROM (VALUES
    ('saxony_cottbus_1952', 'saxony'),
    ('brandenburg_cottbus_1952', 'brandenburg_province')
) AS v(packet_code, mother_code)
JOIN org.org p ON p.code = v.packet_code
JOIN org.org m ON m.code = v.mother_code
JOIN org.org c ON c.code = 'bezirk_cottbus'
ON CONFLICT (divisible_id, divided_merg_id) DO UPDATE
SET divisible_trm    = EXCLUDED.divisible_trm,
    divided_merg_frm = EXCLUDED.divided_merg_frm,
    divided_merg_trm = EXCLUDED.divided_merg_trm,
    merged_id        = EXCLUDED.merged_id,
    merged_frm       = EXCLUDED.merged_frm;

UPDATE org.org o
SET note = 'Мейсенская марка → курфюршество / герцогство / королевство / Freistaat / земля Саксония. '
    || 'Одно лицо: frm=2.4 Separ из saxon_east 20.05.0965 (аппарат Мейсена, мать жива). '
    || '1423/1485/1547/1806/1918/1934 — смена вывески и имён, не convert. '
    || '1815 спин-офф земель в Пруссию — ядро в Дрездене живо, пакет separ_acqu вне этого seed. '
    || 'Закон ГДР 23.07.1952, дата закрытия 24.07.1952 (последний день земли, ADR 005). '
    || 'Конец divis 2.3.0: округа Дрезден / Лейпциг / Хемниц с 25.07.1952. '
    || 'Доля Хойерсверда/Вайсвассер — пакет divis_merg в Котбус. '
    || 'Источник: docs/examples/Sachsen_26-1223.md'
WHERE o.code = 'saxony';

UPDATE org.org o
SET note = 'Провинция / Марка / земля Бранденбург. Одно лицо: create_simple 30.04.1815 '
    || '(указ о провинциальных учреждениях, сборка крайсов внутри Пруссии). '
    || '1945–1947 Марка / земля, СЗО / ГДР — имена, не новый id. '
    || 'Текущий brandenburg — линия Пруссии до 1947, не это лицо. '
    || 'Раздел 1952: последний день 24.07 (ADR 005), конец divis 2.8.1. '
    || 'Доля в Котбус — пакет divis_merg, Котбус с 25.07.1952 как merge. '
    || 'Потсдам / Франкфурт и северные доли вне узкого среза. '
    || 'Источник: docs/examples/Sachsen_26-1223.md, поправка 23.12 без разрыва 1945.'
WHERE o.code = 'brandenburg_province'
  AND NOT EXISTS (
      SELECT 1 FROM org.org c WHERE c.code = 'bezirk_potsdam'
  );

COMMIT;
