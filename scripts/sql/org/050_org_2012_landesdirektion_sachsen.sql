-- 050_org_2012_landesdirektion_sachsen.sql
-- Исторический пакет: слияние трёх саксонских округов в Landesdirektion Sachsen.
-- Снят пакетом 051: округа — территориальные лица и закрываются simple;
--   Landesdirektion — орган земли, не их преемник.
-- Повтор 050 ничего не пишет.
-- Полка landesdirektion снята 052.
-- Требует: 024–027. Идемпотентно.

BEGIN;

-- no-op: действующее закрытие округов — 051.

COMMIT;

-- VERIFY:
-- SELECT code FROM org.org WHERE code = 'landesdirektion_sachsen';
-- -- после 051: 0 строк
