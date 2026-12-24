-- 037_org_saxony_seed.sql
-- Seed: saxony — Мейсен → Саксония, одно лицо 0965-05-20 … 1952-07-24.
-- Канон разбора: docs/examples/Sachsen_26-1223.md
-- ЖЦ: separ ← saxon_east (мать жива, тот же день, что brandenburg ← saxon_east).
-- Имена: смена вывески без convert / нового id.
-- Конец: simple 0.0.0 до пакета 043. После 043 не откатывать divis.
-- Вне этого пакета: part_of, 1815 separ_acqu, Виттенберг, эрнестинцы, saxon_east 1816.
--
-- Запись канона: org_real + org_create_separ + org_end_simple + имена.
-- org_reor_separ — только зеркало для живого deferred ct_org_reor_sync (P6 ещё не DROP).
-- org_party — до org_real: FK org_real_party_fk не DEFERRABLE.
-- Требует: 017, 019, 024–027, 030–031, 036. Идемпотентно.

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. org.saxony
-- ---------------------------------------------------------------------------
INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
VALUES (
    'saxony',
    'Мейсенская марка → курфюршество / герцогство / королевство / Freistaat / земля Саксония. '
        || 'Одно лицо: frm=2.4 Separ из saxon_east 20.05.0965 (аппарат Мейсена, мать жива). '
        || '1423/1485/1547/1806/1918/1934 — смена вывески и имён, не convert. '
        || '1815 спин-офф земель в Пруссию — ядро в Дрездене живо, пакет separ_acqu вне этого seed. '
        || 'Закон ГДР 23.07.1952, дата закрытия 24.07.1952 (последний день земли, ADR 005). '
        || 'До пакета 043 конец simple, после 043 — divis на те же округа. '
        || 'Источник: docs/examples/Sachsen_26-1223.md',
    'real',
    '2.4',
    DATE '0965-05-20',
    NULL,
    NULL
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    kind       = EXCLUDED.kind,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date;

-- ---------------------------------------------------------------------------
-- 2. party + real
-- ---------------------------------------------------------------------------
INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code = 'saxony'
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_real (org_id, create_type, end_type)
SELECT o.id, 'separ', NULL
FROM org.org o
WHERE o.code = 'saxony'
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type;

-- ---------------------------------------------------------------------------
-- 3. create separ ← saxon_east. legacy-зеркало для ct_org_reor_sync
-- ---------------------------------------------------------------------------
INSERT INTO org.org_create_separ (org_id, create_type, spinning_id, event_date)
SELECT c.id, 'separ', s.id, DATE '0965-05-20'
FROM org.org c
CROSS JOIN org.org s
WHERE c.code = 'saxony' AND s.code = 'saxon_east'
ON CONFLICT (org_id) DO UPDATE
SET spinning_id = EXCLUDED.spinning_id,
    event_date  = EXCLUDED.event_date;

INSERT INTO org.org_reor_separ (separable_id, separated_id, separated_frm)
SELECT s.id, c.id, '2.4'
FROM org.org s
CROSS JOIN org.org c
WHERE s.code = 'saxon_east' AND c.code = 'saxony'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_reor_separ r
      WHERE r.separable_id = s.id AND r.separated_id = c.id
  );

-- ---------------------------------------------------------------------------
-- 4. Периоды формулы (тот же id)
-- ---------------------------------------------------------------------------
INSERT INTO org.org_name_form (org_id, name_form_id, valid_from, note)
SELECT o.id, nf.id, v.valid_from::date, v.note
FROM (VALUES
    ('mark',       '0965-05-20', 'Markgrafschaft Meißen, frm org'),
    ('electorate', '1423-01-06', 'Курфюршество после Виттенберга, аппарат мейсенский'),
    ('duchy',      '1485-08-26', 'Альбертинское герцогство, эрнестинский спин-офф вне seed'),
    ('electorate', '1547-05-19', 'Курфюршество возвращено дрезденской канцелярии'),
    ('kingdom',    '1806-12-11', 'Königreich Sachsen, Познанский мир'),
    ('freistaat',  '1918-11-13', 'Freistaat Sachsen, отречение короля'),
    ('state',      '1934-01-30', 'Земля без суверенитета, 1945 Landesverwaltung / земля ГДР — тот же аппарат')
) AS v(form_code, valid_from, note)
JOIN org.org o ON o.code = 'saxony'
JOIN org.name_form nf ON nf.code = v.form_code
ON CONFLICT (org_id, valid_from) DO UPDATE
SET name_form_id = EXCLUDED.name_form_id,
    note         = EXCLUDED.note;

-- ---------------------------------------------------------------------------
-- 5. Имена de / en / ru, full + short
-- ---------------------------------------------------------------------------
INSERT INTO org.org_name (org_name_form_id, language_code, kind_code, valid_from, name)
SELECT f.id, v.lang, v.kind, f.valid_from, v.name
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id AND o.code = 'saxony'
JOIN (VALUES
    ('0965-05-20', 'de', 'full',  'Markgrafschaft Meißen'),
    ('0965-05-20', 'de', 'short', 'Meißen'),
    ('0965-05-20', 'en', 'full',  'Margraviate of Meissen'),
    ('0965-05-20', 'en', 'short', 'Meissen'),
    ('0965-05-20', 'ru', 'full',  'Мейсенская марка'),
    ('0965-05-20', 'ru', 'short', 'Мейсен'),
    ('1423-01-06', 'de', 'full',  'Kurfürstentum Sachsen'),
    ('1423-01-06', 'de', 'short', 'Sachsen'),
    ('1423-01-06', 'en', 'full',  'Electorate of Saxony'),
    ('1423-01-06', 'en', 'short', 'Saxony'),
    ('1423-01-06', 'ru', 'full',  'Курфюршество Саксония'),
    ('1423-01-06', 'ru', 'short', 'Саксония'),
    ('1485-08-26', 'de', 'full',  'Herzogtum Sachsen'),
    ('1485-08-26', 'de', 'short', 'Sachsen'),
    ('1485-08-26', 'en', 'full',  'Duchy of Saxony'),
    ('1485-08-26', 'en', 'short', 'Saxony'),
    ('1485-08-26', 'ru', 'full',  'Герцогство Саксония'),
    ('1485-08-26', 'ru', 'short', 'Саксония'),
    ('1547-05-19', 'de', 'full',  'Kurfürstentum Sachsen'),
    ('1547-05-19', 'de', 'short', 'Sachsen'),
    ('1547-05-19', 'en', 'full',  'Electorate of Saxony'),
    ('1547-05-19', 'en', 'short', 'Saxony'),
    ('1547-05-19', 'ru', 'full',  'Курфюршество Саксония'),
    ('1547-05-19', 'ru', 'short', 'Саксония'),
    ('1806-12-11', 'de', 'full',  'Königreich Sachsen'),
    ('1806-12-11', 'de', 'short', 'Sachsen'),
    ('1806-12-11', 'en', 'full',  'Kingdom of Saxony'),
    ('1806-12-11', 'en', 'short', 'Saxony'),
    ('1806-12-11', 'ru', 'full',  'Королевство Саксония'),
    ('1806-12-11', 'ru', 'short', 'Саксония'),
    ('1918-11-13', 'de', 'full',  'Freistaat Sachsen'),
    ('1918-11-13', 'de', 'short', 'Sachsen'),
    ('1918-11-13', 'en', 'full',  'Free State of Saxony'),
    ('1918-11-13', 'en', 'short', 'Saxony'),
    ('1918-11-13', 'ru', 'full',  'Свободное государство Саксония'),
    ('1918-11-13', 'ru', 'short', 'Саксония'),
    ('1934-01-30', 'de', 'full',  'Land Sachsen'),
    ('1934-01-30', 'de', 'short', 'Sachsen'),
    ('1934-01-30', 'en', 'full',  'State of Saxony'),
    ('1934-01-30', 'en', 'short', 'Saxony'),
    ('1934-01-30', 'ru', 'full',  'Земля Саксония'),
    ('1934-01-30', 'ru', 'short', 'Саксония')
) AS v(from_d, lang, kind, name)
  ON f.valid_from = v.from_d::date
ON CONFLICT (org_name_form_id, language_code, kind_code, valid_from) DO UPDATE
SET name = EXCLUDED.name;

-- ---------------------------------------------------------------------------
-- 6. Конец simple 24.07.1952 (последний день земли, акт 23.07). После 043 не трогать.
-- ---------------------------------------------------------------------------
UPDATE org.org_real r
SET end_type = 'simple'
FROM org.org o
WHERE r.org_id = o.id
  AND o.code = 'saxony'
  AND (r.end_type IS NULL OR r.end_type = 'simple')
  AND NOT EXISTS (
      SELECT 1 FROM org.org_end_divis e WHERE e.org_id = o.id
  );

INSERT INTO org.org_end_simple (org_id, end_type, event_date)
SELECT o.id, 'simple', DATE '1952-07-24'
FROM org.org o
WHERE o.code = 'saxony'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_end_divis e WHERE e.org_id = o.id
  )
ON CONFLICT (org_id) DO UPDATE
SET event_date = EXCLUDED.event_date;

COMMIT;

-- VERIFY:
-- SELECT o.code, r.create_type, r.end_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN ('saxony','saxon_east','brandenburg')
-- ORDER BY o.code
--
-- SELECT s.code AS spinning, c.code AS separated, to_char(cs.event_date,'YYYY-MM-DD')
-- FROM org.org_create_separ cs
-- JOIN org.org s ON s.id = cs.spinning_id
-- JOIN org.org c ON c.id = cs.org_id
-- WHERE c.code = 'saxony' OR s.code = 'saxon_east'
--
-- SELECT to_char(period_from,'YYYY-MM-DD') pf,
--        to_char(period_to_inclusive,'YYYY-MM-DD') pti,
--        language_code, name_form_code, full_name, short_name
-- FROM org.org_name_matrix('saxony')
-- ORDER BY period_from, language_code
-- Ожидание: 7 периодов × 3 языка.
--
-- SELECT org_code, name_text
-- FROM org.org_real_name_search
-- WHERE org_code = 'saxony' AND name_text ILIKE '%саксон%'
