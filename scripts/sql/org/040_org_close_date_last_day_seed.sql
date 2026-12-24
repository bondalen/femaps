-- 040_org_close_date_last_day_seed.sql
-- ADR 005 / план 0007 ★4.6.2.8.3: stored дата закрытия = последний день жизни.
-- День акта остаётся в note. Пакет east_prussia_ussr — 1945-08-02.
-- saxony: 1952-07-24, конец пока simple; divis и округа — seed 1952.
-- Требует: 013–017, 022, 024–027, 034, 037. Идемпотентно.

BEGIN;

-- ---------------------------------------------------------------------------
-- 1. Канон записи: event_date конца real → триггер 026 зеркалит org.trm_date
-- ---------------------------------------------------------------------------
UPDATE org.org_end_acqui e
SET event_date = v.close_d
FROM org.org o
JOIN (VALUES
    ('austria',    DATE '1938-03-12'),
    ('kiev',       DATE '1793-04-23'),
    ('vladimir',   DATE '1389-05-18'),
    ('saxon_east', DATE '1816-04-29')
) AS v(code, close_d) ON v.code = o.code
WHERE e.org_id = o.id
  AND e.event_date IS DISTINCT FROM v.close_d;

UPDATE org.org_end_simple e
SET event_date = v.close_d
FROM org.org o
JOIN (VALUES
    ('ussr',            DATE '1991-12-25'),
    ('brandenburg',     DATE '1947-02-24'),
    ('saxony',          DATE '1952-07-24'),
    ('accept_num_demo', DATE '1919-12-31')
) AS v(code, close_d) ON v.code = o.code
WHERE e.org_id = o.id
  AND e.event_date IS DISTINCT FROM v.close_d;

UPDATE org.org_end_divis e
SET event_date = DATE '1945-08-01'
FROM org.org o
WHERE e.org_id = o.id
  AND o.code = 'prussia_duchy'
  AND e.event_date IS DISTINCT FROM DATE '1945-08-01';

-- fixture: 022 пишет org.trm напрямую; выровнять, если CTI-конец уже новый
UPDATE org.org o
SET trm_date = DATE '1919-12-31'
WHERE o.code = 'accept_num_demo'
  AND o.trm_date IS DISTINCT FROM DATE '1919-12-31';

-- ---------------------------------------------------------------------------
-- 2. Notes: день акта + последний день жизни
-- ---------------------------------------------------------------------------
UPDATE org.org SET note =
    'Австрия; прекращение присоединением к Германии. '
    || 'Акт 13.03.1938; дата закрытия 12.03.1938 (последний день жизни, ADR 005).'
WHERE code = 'austria';

UPDATE org.org SET note =
    'Линия ВКК→Киевское кн.→воеводство. Учётный frm = имперская дата 08.09.862 '
    || '(григорианская колонка, вариант A). 882 релокация, 1169/1240/1471/1667 — тот же id '
    || '(convert/статус/оккупация/Membership, не новый org). Источник: docs/26-1125_google_org_chat.md '
    || 'Закрытие УПРОЩЕНО: Absorb→moscow. Указ 13.04.1793 юл. = 24.04.1793 гр.; '
    || 'дата закрытия 23.04.1793 (последний день жизни, ADR 005). '
    || 'Исторически ближе divis+acqu в КН и ИзГ; полная раскладка принимающих — вне текущего этапа.'
WHERE code = 'kiev';

UPDATE org.org SET note =
    'РСЗ→ВКВ. frm=2.4 Separ из kiev; учётный якорь 01.07.988 '
    || '(середина вероятного года посажения стола в Ростове; григорианская колонка, вариант A). '
    || '1157 суверенитет/штаб во Владимир — тот же id (convert). '
    || 'Absorb→moscow: смерть Донского / сила завещания 19.05.1389; '
    || 'дата закрытия 18.05.1389 (последний день жизни, ADR 005).'
WHERE code = 'vladimir';

UPDATE org.org SET note =
    'Союз ССР — отдельное лицо (надстройка), не convert ствола moscow/РСФСР/РФ. '
    || 'frm = договор 30.12.1922; декларация о роспуске 26.12.1991; '
    || 'дата закрытия 25.12.1991 (последний день жизни, ADR 005). '
    || 'Членство России: org_rel part_of moscow⊂ussr (даты на ребре NULL).'
WHERE code = 'ussr';

UPDATE org.org SET note =
    'Саксонская Восточная марка (Marca Geronis) → Марка Лаузиц / Нижняя Лужица. '
    || 'Учётный frm = 01.07.0929 (середина ~929 — Legatio Зигфрида, Мерзебург; тот же аппарат). '
    || '937 Геро, 965 Separ Северной марки (мать жива), 1367 Богемия, 1635 Саксония — convert/part_of, не новый id. '
    || 'Absorb→brandenburg: роспуск Oberamtsregierung в Люббене 30.04.1816; '
    || 'дата закрытия 29.04.1816 (последний день жизни, ADR 005). '
    || 'Источник: docs/26-1126_google_org_chat.md'
WHERE code = 'saxon_east';

UPDATE org.org SET note =
    'Северная марка → Марка/Курфюршество Бранденбург → Королевство/Freistaat Пруссия (берлинское ядро). '
    || 'frm=2.4 Separ из saxon_east 20.05.0965. 1157/1356/1701/1918 — convert (тот же id); бренд «Пруссия» с 1701. '
    || 'Kontrollratsgesetz Nr. 46 от 25.02.1947; дата закрытия 24.02.1947 (последний день жизни, ADR 005), без правопреемника. '
    || 'Поглощает суверенитет Кенигсберга в холдинг (part_of), не Acqui аппарата.'
WHERE code = 'brandenburg';

UPDATE org.org SET note =
    'Прусское ландмейстерство / Орденштаат → Герцогство Пруссия → провинция Пруссия/Восточная Пруссия (Кенигсберг). '
    || 'frm=1.0 26.03.1226 (Золотая булла Римини). 1525 секуляризация, провинциальный статус — convert. '
    || '1618 личная уния с Берлином; с 18.01.1701 part_of brandenburg (понижение, не Acqui). '
    || 'Потсдам 02.08.1945; дата закрытия 01.08.1945 (последний день жизни, ADR 005); '
    || 'пакет east_prussia_ussr с 02.08.1945. Польская доля — позже.'
WHERE code = 'prussia_duchy';

UPDATE org.org SET note =
    'Промежуточное лицо: северная доля Восточной Пруссии при разделении с присоединением к СССР. '
    || 'frm=2.6 / trm=2.6.2, жизнь 02.08.1945 (Потсдам; мать закрыта 01.08.1945, ADR 005). '
    || 'Acquiring = ussr. Южная доля → Польша — отдельный divided_acqu позже.'
WHERE code = 'east_prussia_ussr';

UPDATE org.org SET note =
    'Мейсенская марка → курфюршество / герцогство / королевство / Freistaat / земля Саксония. '
    || 'Одно лицо: frm=2.4 Separ из saxon_east 20.05.0965 (аппарат Мейсена, мать жива). '
    || '1423/1485/1547/1806/1918/1934 — смена вывески и имён, не convert. '
    || '1815 спин-офф земель в Пруссию — ядро в Дрездене живо, пакет separ_acqu вне этого seed. '
    || 'Закон ГДР 23.07.1952; дата закрытия 24.07.1952 (последний день земли, ADR 005). '
    || 'Три округа 1952 не заведены → конец simple, не divis. '
    || 'Источник: docs/examples/Sachsen_26-1223.md'
WHERE code = 'saxony';

UPDATE org.org SET note =
    'Fixture ★1.8.7: отмена номера без смены имени/формулы. '
    || 'Не историческое лицо. num=5 [1900-01-01, 1910-01-01); имена живут до trm 1919-12-31.'
WHERE code = 'accept_num_demo';

UPDATE org.org_name_form f
SET note = 'Freistaat Preußen → trm 1947-02-24'
FROM org.org o
WHERE f.org_id = o.id
  AND o.code = 'brandenburg'
  AND f.valid_from = DATE '1918-11-09';

UPDATE org.org_rel_composition c
SET note =
    'Бранденбург/Пруссия (берлинское ядро) в составе Германии с провозглашения империи. '
    || 'eff_to из trm brandenburg (последний день 24.02.1947; Kontrollratsgesetz Nr. 46 от 25.02.1947). '
    || 'Тип unit (P-3.1); не Absorb. План 0006 ★3.4.'
FROM org.org p
JOIN org.org w ON w.code = 'germany'
WHERE c.part_id = p.id
  AND c.whole_id = w.id
  AND p.code = 'brandenburg';

COMMIT;

-- VERIFY:
-- SELECT code, to_char(trm_date,'YYYY-MM-DD') FROM org.org
--  WHERE code IN ('austria','kiev','vladimir','ussr','saxon_east','brandenburg',
--                 'prussia_duchy','east_prussia_ussr','saxony','accept_num_demo')
--  ORDER BY code;
-- SELECT o.code, to_char(e.event_date,'YYYY-MM-DD')
--   FROM org.org_end_acqui e JOIN org.org o ON o.id=e.org_id;
-- SELECT code FROM org.org
--  WHERE code IN ('prussia_duchy','east_prussia_ussr')
--    AND frm_date <= DATE '1945-08-02' AND (trm_date IS NULL OR trm_date >= DATE '1945-08-02');
-- -- ожидание: только east_prussia_ussr
