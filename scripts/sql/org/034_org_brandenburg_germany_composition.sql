-- 034_org_brandenburg_germany_composition.sql
-- ★3.4: brandenburg ⊂ germany (unit, de_jure).
-- valid_from = germany.frm (1871-01-18); valid_to NULL → eff_to = brandenburg.trm (1947-02-24).
-- Канон: docs/org/26-1215_org_structure.md · план 0006 · стык 0002/1124 «3.3+».
-- Требует: 030–033. Не пишет legacy org_rel. Идемпотентно.

BEGIN;

INSERT INTO org.org_rel_composition (
    part_id, whole_id, composition_type, layer, valid_from, valid_to, note
)
SELECT
    p.id,
    w.id,
    'unit',
    'de_jure',
    DATE '1871-01-18',
    NULL,
    'Бранденбург/Пруссия (берлинское ядро) в составе Германии с провозглашения империи. '
        || 'eff_to из trm brandenburg (последний день 24.02.1947; Kontrollratsgesetz Nr. 46 от 25.02.1947). '
        || 'Тип unit (P-3.1); не Absorb. План 0006 ★3.4.'
FROM org.org p
CROSS JOIN org.org w
WHERE p.code = 'brandenburg' AND w.code = 'germany'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_rel_composition c
      WHERE c.part_id = p.id
        AND c.whole_id = w.id
        AND c.composition_type = 'unit'
        AND c.layer = 'de_jure'
        AND c.valid_from IS NOT DISTINCT FROM DATE '1871-01-18'
  );

COMMIT;

-- VERIFY:
-- SELECT part_code, whole_code, composition_type, layer,
--        to_char(eff_from,'YYYY-MM-DD') eff_from,
--        to_char(eff_to,'YYYY-MM-DD') eff_to
-- FROM org.org_rel_composition_effective
-- WHERE part_code='brandenburg' AND whole_code='germany';
