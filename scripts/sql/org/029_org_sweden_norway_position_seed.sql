-- 029_org_sweden_norway_position_seed.sql
-- Seed P-2.1b / ★2.4: head SE + имена 1973; norway + head; SE–NO personal_union.
-- Требует: 023 (sweden), 024–027 (CTI), 028 (position).
-- Анти-микс: уния НЕ в org_rel / composition.
-- Идемпотентно: ON CONFLICT / NOT EXISTS.

BEGIN;

-- language no (для имён NO)
INSERT INTO org.language (code, name_en, name_native) VALUES
    ('no', 'Norwegian', 'Norsk')
ON CONFLICT (code) DO UPDATE
SET name_en     = EXCLUDED.name_en,
    name_native = EXCLUDED.name_native;

-- ---------------------------------------------------------------------------
-- org.norway (юрлицо унии 1814–1905 и далее; frm = избрание Карла XIII)
-- ---------------------------------------------------------------------------
INSERT INTO org.org (code, note, frm_method, frm_date, trm_method, trm_date, kind)
VALUES (
    'norway',
    'Королевство Норвегия — отдельное юрлицо относительно Швеции. '
        || 'frm=04.11.1814 (избрание Карла XIII королём Норвегии / старт личной унии). '
        || 'Аппараты SE и NO разделены; уния только через должности (028/029). '
        || 'Источник: docs/examples/Sweden.md.',
    '1.0',
    DATE '1814-11-04',
    NULL,
    NULL,
    'real'
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date,
    trm_method = EXCLUDED.trm_method,
    trm_date   = EXCLUDED.trm_date,
    kind       = COALESCE(org.org.kind, EXCLUDED.kind);

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'simple', NULL
FROM org.org o
WHERE o.code = 'norway'
  AND NOT EXISTS (SELECT 1 FROM org.org_real r WHERE r.org_id = o.id);

INSERT INTO org.org_create_simple (org_id, create_type, event_date)
SELECT o.id, 'simple', DATE '1814-11-04'
FROM org.org o
WHERE o.code = 'norway'
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

-- kingdom formula @ frm (политоним; титул главы — в position_name*)
INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, DATE '1814-11-04',
       'Полка kingdom; уния с SE — через org_position_additional, не part_of.'
FROM org.org o
CROSS JOIN org.name_form nf
WHERE o.code = 'norway' AND nf.code = 'kingdom'
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, DATE '1814-11-04', v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'norway'
CROSS JOIN (VALUES
    ('sv', 'full',  'Kongeriket Norge'),
    ('sv', 'short', 'Norge'),
    ('en', 'full',  'Kingdom of Norway'),
    ('en', 'short', 'Norway'),
    ('de', 'full',  'Königreich Norwegen'),
    ('de', 'short', 'Norwegen'),
    ('ru', 'full',  'Королевство Норвегия'),
    ('ru', 'short', 'Норвегия'),
    ('no', 'full',  'Kongeriket Norge'),
    ('no', 'short', 'Norge')
) AS v(lang, kind, name)
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- ---------------------------------------------------------------------------
-- Head SE (ord=1): тот же id навсегда; 1973 — только имена
-- ---------------------------------------------------------------------------
INSERT INTO org.org_position (org_real_id, ord, valid_from, valid_to, note)
SELECT r.org_id, 1, o.frm_date, NULL,
       'ЕИО / король Швеции. Смена титула 15.09.1973 — org_position_name, не новая head.'
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id
WHERE o.code = 'sweden'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_position p
      WHERE p.org_real_id = r.org_id AND p.ord = 1
  );

INSERT INTO org.org_position_head (position_id, org_real_id)
SELECT p.id, p.org_real_id
FROM org.org_position p
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'sweden'
WHERE p.ord = 1
ON CONFLICT (position_id) DO NOTHING;

-- формула king @ frm должности
INSERT INTO org.org_position_name_form (position_id, name_form_id, valid_from, note)
SELECT p.id, nf.id, p.valid_from,
       'Полка king; строки титула — до/после 1973-09-15 (C004).'
FROM org.org_position p
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'sweden'
JOIN org.name_form nf ON nf.code = 'king'
WHERE p.ord = 1
ON CONFLICT (position_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

-- титул до 1973-09-15
INSERT INTO org.org_position_name (
    position_name_form_id, language_code, kind_code, valid_from, valid_to, name
)
SELECT f.id, v.lang, v.kind, f.valid_from, DATE '1973-09-15', v.name
FROM org.org_position_name_form f
JOIN org.org_position p ON p.id = f.position_id
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'sweden'
CROSS JOIN (VALUES
    ('sv', 'full',  'Sveriges, Götes och Vendes konung'),
    ('en', 'full',  'King of the Swedes, the Goths and the Wends'),
    ('de', 'full',  'König der Schweden, der Goten und der Wenden'),
    ('ru', 'full',  'Король свеев, гётов и вендов')
) AS v(lang, kind, name)
ON CONFLICT (position_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET valid_to = EXCLUDED.valid_to,
    name     = EXCLUDED.name;

-- титул с 1973-09-15 (тот же position / form id)
INSERT INTO org.org_position_name (
    position_name_form_id, language_code, kind_code, valid_from, valid_to, name
)
SELECT f.id, v.lang, v.kind, DATE '1973-09-15', NULL, v.name
FROM org.org_position_name_form f
JOIN org.org_position p ON p.id = f.position_id
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'sweden'
CROSS JOIN (VALUES
    ('sv', 'full',  'Sveriges konung'),
    ('en', 'full',  'King of Sweden'),
    ('de', 'full',  'König von Schweden'),
    ('ru', 'full',  'Король Швеции')
) AS v(lang, kind, name)
ON CONFLICT (position_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET valid_to = EXCLUDED.valid_to,
    name     = EXCLUDED.name;

-- ---------------------------------------------------------------------------
-- Head NO (ord=1)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_position (org_real_id, ord, valid_from, valid_to, note)
SELECT r.org_id, 1, DATE '1814-11-04', NULL,
       'ЕИО / король Норвегии. В унии 1814–1905 — additional к head SE.'
FROM org.org o
JOIN org.org_real r ON r.org_id = o.id
WHERE o.code = 'norway'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_position p
      WHERE p.org_real_id = r.org_id AND p.ord = 1
  );

INSERT INTO org.org_position_head (position_id, org_real_id)
SELECT p.id, p.org_real_id
FROM org.org_position p
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'norway'
WHERE p.ord = 1
ON CONFLICT (position_id) DO NOTHING;

INSERT INTO org.org_position_name_form (position_id, name_form_id, valid_from, note)
SELECT p.id, nf.id, p.valid_from, 'Полка king (Норвегия).'
FROM org.org_position p
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'norway'
JOIN org.name_form nf ON nf.code = 'king'
WHERE p.ord = 1
ON CONFLICT (position_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

INSERT INTO org.org_position_name (
    position_name_form_id, language_code, kind_code, valid_from, valid_to, name
)
SELECT f.id, v.lang, v.kind, f.valid_from, NULL, v.name
FROM org.org_position_name_form f
JOIN org.org_position p ON p.id = f.position_id
JOIN org.org o ON o.id = p.org_real_id AND o.code = 'norway'
CROSS JOIN (VALUES
    ('no', 'full',  'Norges konge'),
    ('sv', 'full',  'Norges konung'),
    ('en', 'full',  'King of Norway'),
    ('de', 'full',  'König von Norwegen'),
    ('ru', 'full',  'Король Норвегии')
) AS v(lang, kind, name)
ON CONFLICT (position_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- ---------------------------------------------------------------------------
-- Личная уния SE–NO 1814-11-04 … 1905-10-26
-- ---------------------------------------------------------------------------
INSERT INTO org.org_position_additional (
    primary_position_id,
    additional_position_id,
    additional_type,
    valid_from,
    valid_to,
    note
)
SELECT
    pse.id,
    pno.id,
    'personal_union',
    DATE '1814-11-04',
    DATE '1905-10-26',
    'Шведско-норвежская личная уния (Мос / Карлстад). Два org_real, две head; '
        || 'не part_of. docs/examples/Sweden.md.'
FROM org.org_position pse
JOIN org.org ose ON ose.id = pse.org_real_id AND ose.code = 'sweden'
CROSS JOIN org.org_position pno
JOIN org.org ono ON ono.id = pno.org_real_id AND ono.code = 'norway'
WHERE pse.ord = 1
  AND pno.ord = 1
  AND NOT EXISTS (
    SELECT 1 FROM org.org_position_additional a
    WHERE a.primary_position_id = pse.id
      AND a.additional_position_id = pno.id
      AND a.additional_type = 'personal_union'
      AND a.valid_from = DATE '1814-11-04'
  );

COMMIT;

-- VERIFY:
-- SELECT o.code, p.id, h.position_id IS NOT NULL AS is_head
--   FROM org.org_position p JOIN org.org o ON o.id=p.org_real_id
--   LEFT JOIN org.org_position_head h ON h.position_id=p.id
--   WHERE o.code IN ('sweden','norway');
-- SELECT additional_type, valid_from, valid_to FROM org.org_position_additional;
-- SELECT language_code, valid_from, valid_to, name FROM org.org_position_name_effective
--   WHERE org_real_id=(SELECT id FROM org.org WHERE code='sweden') AND language_code='sv'
--   ORDER BY valid_from;
