-- 044_org_1952_separ_acqu_cottbus.sql
-- План 0007 ★4.6.2.9.4: четвёртая доля Саксонии к Котбусу.
-- Исторический пакет separ_acqu. После 045 Котбус = merge, повтор 044 ничего не пишет.
-- Пакет separ_acqu: spinning = saxony, absorbing = bezirk_cottbus.
-- date_spun = date_absorbed = 1952-07-24 (последний день пакета, ADR 005).
-- Районы Хойерсверда / Вайсвассер без своих org: безаппаратная доля, только create.
-- Мать в этот день ещё жива, конец saxony остаётся divis 2.3.0 (043).
-- Требует: 024–027, 030–031, 037, 043. Идемпотентно.
-- Пока жив ct_org_reor_sync: зеркало org_reor_separ_acqu после frm=2.7 и trm=2.7.0.

BEGIN;

INSERT INTO org.org (code, note, kind, frm_method, frm_date, trm_method, trm_date)
SELECT
    'saxony_cottbus_1952',
    'Пакет separ_acqu: районы Хойерсверда и Вайсвассер из saxony к bezirk_cottbus. '
        || 'Жизнь пакета 24.07.1952. Котбус открыт 25.07.1952. '
        || 'Свои org у районов не заводили.',
    'temp',
    '2.7',
    DATE '1952-07-24',
    '2.7.0',
    DATE '1952-07-24'
WHERE EXISTS (
    SELECT 1 FROM org.org c
    JOIN org.org_real r ON r.org_id = c.id
    WHERE c.code = 'bezirk_cottbus' AND r.create_type = 'divis'
)
ON CONFLICT (code) DO UPDATE
SET note       = EXCLUDED.note,
    kind       = EXCLUDED.kind,
    frm_method = EXCLUDED.frm_method,
    frm_date   = EXCLUDED.frm_date,
    trm_method = EXCLUDED.trm_method,
    trm_date   = EXCLUDED.trm_date
WHERE org.frm_method = '2.7';

INSERT INTO org.org_party (org_id)
SELECT o.id
FROM org.org o
WHERE o.code = 'saxony_cottbus_1952'
  AND o.frm_method = '2.7'
ON CONFLICT (org_id) DO NOTHING;

INSERT INTO org.org_temp (org_id, create_type)
SELECT o.id, 'separ_acqu'
FROM org.org o
WHERE o.code = 'saxony_cottbus_1952'
  AND o.frm_method = '2.7'
ON CONFLICT (org_id) DO UPDATE
SET create_type = EXCLUDED.create_type
WHERE org.org_temp.create_type = 'separ_acqu';

INSERT INTO org.org_create_separ_acqu (
    org_id, create_type, spinning_id, absorbing_id, date_spun, date_absorbed
)
SELECT p.id, 'separ_acqu', s.id, c.id, DATE '1952-07-24', DATE '1952-07-24'
FROM org.org p
CROSS JOIN org.org s
CROSS JOIN org.org c
JOIN org.org_real cr ON cr.org_id = c.id AND cr.create_type = 'divis'
WHERE p.code = 'saxony_cottbus_1952'
  AND p.frm_method = '2.7'
  AND s.code = 'saxony'
  AND c.code = 'bezirk_cottbus'
ON CONFLICT (org_id) DO UPDATE
SET spinning_id   = EXCLUDED.spinning_id,
    absorbing_id  = EXCLUDED.absorbing_id,
    date_spun     = EXCLUDED.date_spun,
    date_absorbed = EXCLUDED.date_absorbed;

INSERT INTO org.org_reor_separ_acqu (
    separable_id, separated_acqu_id, separated_acqu_frm, separated_acqu_trm, acquiring_id
)
SELECT s.id, p.id, '2.7', '2.7.0', c.id
FROM org.org p
CROSS JOIN org.org s
CROSS JOIN org.org c
JOIN org.org_real cr ON cr.org_id = c.id AND cr.create_type = 'divis'
WHERE p.code = 'saxony_cottbus_1952'
  AND p.frm_method = '2.7'
  AND s.code = 'saxony'
  AND c.code = 'bezirk_cottbus'
  AND NOT EXISTS (
      SELECT 1 FROM org.org_reor_separ_acqu r
      WHERE r.separable_id = s.id AND r.separated_acqu_id = p.id
  );

COMMIT;

-- VERIFY:
-- SELECT o.code, o.kind, t.create_type,
--        o.frm_method, to_char(o.frm_date,'YYYY-MM-DD') frm,
--        o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_temp t ON t.org_id = o.id
-- WHERE o.code = 'saxony_cottbus_1952';
--
-- SELECT s.code AS spinning, p.code AS packet, c.code AS absorbing,
--        to_char(a.date_spun,'YYYY-MM-DD') spun,
--        to_char(a.date_absorbed,'YYYY-MM-DD') absorbed
-- FROM org.org_create_separ_acqu a
-- JOIN org.org p ON p.id = a.org_id
-- JOIN org.org s ON s.id = a.spinning_id
-- JOIN org.org c ON c.id = a.absorbing_id
-- WHERE p.code = 'saxony_cottbus_1952';
--
-- SELECT o.code, r.end_type, o.trm_method, to_char(o.trm_date,'YYYY-MM-DD') trm
-- FROM org.org o
-- JOIN org.org_real r ON r.org_id = o.id
-- WHERE o.code IN ('saxony','bezirk_cottbus');
