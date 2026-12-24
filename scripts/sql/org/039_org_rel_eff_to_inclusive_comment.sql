-- 039_org_rel_eff_to_inclusive_comment.sql
-- ADR 005 / план 0007 ★4.6.2.8.2.
-- Derived eff_to из trm участников = последний день жизни (inclusive).
-- Логику VIEW не меняем: UI edgeActiveOn уже читает eff_to как inclusive.
-- Stored valid_to на composition остаётся half-open [from, to) для EXCLUDE.
-- Требует: 015, 033. Идемпотентно: COMMENT ON.

BEGIN;

COMMENT ON VIEW org.org_rel_effective IS
    'org_rel + eff_from/eff_to. NULL valid_to → least(trm участников) = последний день жизни (ADR 005, inclusive).';

COMMENT ON VIEW org.org_rel_composition_effective IS
    'composition + eff_from/eff_to. NULL valid_to → least(trm участников) = последний день жизни (ADR 005, inclusive). Stored valid_to — half-open exclusive для EXCLUDE.';

COMMENT ON COLUMN org.org_rel.valid_to IS
    'NULL = effective end = least(non-null trm) of endpoints as last living day (ADR 005), or open if both living.';

COMMIT;
