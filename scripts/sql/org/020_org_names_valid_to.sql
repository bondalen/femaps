-- 020_org_names_valid_to.sql
-- ★1.8.5: optional valid_to на org_name / org_num + перепись *_effective.
-- Канон: docs/org/26-1203_org_names.md §3 (поверх 26-1127).
-- Требует: 018. org_name_form.valid_to — не в этом скрипте (⏸).
-- Идемпотентно: ADD COLUMN IF NOT EXISTS; CREATE OR REPLACE VIEW.

BEGIN;

-- ---------------------------------------------------------------------------
-- org_num.valid_to (★ 1.8.2.1)
-- ---------------------------------------------------------------------------
ALTER TABLE org.org_num
    ADD COLUMN IF NOT EXISTS valid_to DATE;

COMMENT ON COLUMN org.org_num.valid_to IS
    'NULL = конец по LEAD/потолку формы; NOT NULL = явное сужение (отмена номера). Half-open.';

ALTER TABLE org.org_num DROP CONSTRAINT IF EXISTS org_num_interval_chk;
ALTER TABLE org.org_num
    ADD CONSTRAINT org_num_interval_chk
    CHECK (valid_to IS NULL OR valid_to > valid_from);

-- ---------------------------------------------------------------------------
-- org_name.valid_to (1.8.2.2 ‖)
-- ---------------------------------------------------------------------------
ALTER TABLE org.org_name
    ADD COLUMN IF NOT EXISTS valid_to DATE;

COMMENT ON COLUMN org.org_name.valid_to IS
    'NULL = конец по LEAD/потолку формы; NOT NULL = явное сужение. Half-open.';

ALTER TABLE org.org_name DROP CONSTRAINT IF EXISTS org_name_interval_chk;
ALTER TABLE org.org_name
    ADD CONSTRAINT org_name_interval_chk
    CHECK (valid_to IS NULL OR valid_to > valid_from);

-- ---------------------------------------------------------------------------
-- *_effective (1.8.3): LEAST(chain, valid_to) → parent cap
-- Postgres LEAST игнорирует NULL.
-- DROP: CREATE OR REPLACE не может вставить колонку valid_to в середину.
-- ---------------------------------------------------------------------------
DROP VIEW IF EXISTS org.org_num_effective;
DROP VIEW IF EXISTS org.org_name_effective;
DROP VIEW IF EXISTS org.org_name_form_effective;

CREATE VIEW org.org_name_form_effective AS
SELECT
    f.id,
    f.org_id,
    o.code AS org_code,
    f.name_form_id,
    nf.code AS name_form_code,
    f.valid_from,
    COALESCE(
        lead(f.valid_from) OVER (PARTITION BY f.org_id ORDER BY f.valid_from),
        o.trm_date
    ) AS effective_to,
    f.note
FROM org.org_name_form f
JOIN org.org o ON o.id = f.org_id
JOIN org.name_form nf ON nf.id = f.name_form_id;

COMMENT ON VIEW org.org_name_form_effective IS
    'org_name_form + effective_to = next form valid_from or org.trm_date (half-open)';

CREATE VIEW org.org_name_effective AS
SELECT
    n.id,
    n.org_name_form_id,
    fe.org_id,
    fe.org_code,
    fe.name_form_code,
    n.language_code,
    n.kind_code,
    n.valid_from,
    n.valid_to,
    n.name,
    COALESCE(
        LEAST(
            lead(n.valid_from) OVER (
                PARTITION BY n.org_name_form_id, n.language_code, n.kind_code
                ORDER BY n.valid_from
            ),
            n.valid_to
        ),
        fe.effective_to
    ) AS effective_to
FROM org.org_name n
JOIN org.org_name_form_effective fe ON fe.id = n.org_name_form_id;

COMMENT ON VIEW org.org_name_effective IS
    'org_name + effective_to = LEAST(LEAD, valid_to) or parent form effective_to';

CREATE VIEW org.org_num_effective AS
SELECT
    u.id,
    u.org_name_form_id,
    fe.org_id,
    fe.org_code,
    fe.name_form_code,
    u.valid_from,
    u.valid_to,
    u.value,
    COALESCE(
        LEAST(
            lead(u.valid_from) OVER (
                PARTITION BY u.org_name_form_id ORDER BY u.valid_from
            ),
            u.valid_to
        ),
        fe.effective_to
    ) AS effective_to
FROM org.org_num u
JOIN org.org_name_form_effective fe ON fe.id = u.org_name_form_id;

COMMENT ON VIEW org.org_num_effective IS
    'org_num + effective_to = LEAST(LEAD, valid_to) or parent form effective_to';

COMMIT;

-- VERIFY:
-- SELECT column_name FROM information_schema.columns
-- WHERE table_schema='org' AND table_name IN ('org_name','org_num')
--   AND column_name='valid_to';
-- SELECT org_code, language_code, kind_code,
--        to_char(valid_from,'YYYY-MM-DD') vf,
--        to_char(valid_to,'YYYY-MM-DD') vt,
--        to_char(effective_to,'YYYY-MM-DD') et
-- FROM org.org_name_effective WHERE org_code='brandenburg' AND valid_from = DATE '1701-01-18'
-- ORDER BY kind_code, language_code;
