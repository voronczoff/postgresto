--liquibase formatted sql
--changeset postgresto:fn-patch_json runOnChange:true splitStatements:false logicalFilePath:functions/cumulative_changelog.xml
-- Batch-set a key path inside a jsonb column for many rows in one statement.
--
-- IMPORTANT: jsonb_set() returns NULL when new_value is SQL NULL, which would
-- wipe the whole column. SQL NULL p_value is treated as JSON null instead.
--
-- SELECT postgresto.patch_json(
--   'docs', 'demo', ARRAY['a','b'], ARRAY['Status'], '"Active"'::jsonb
-- );
-- SELECT postgresto.patch_json(
--   'docs', 'demo', ARRAY['a'], ARRAY['Address','City'], '"NYC"'::jsonb,
--   'jsondata', 'id'
-- );
DROP FUNCTION IF EXISTS postgresto.patch_json(text, text, text[], text[], jsonb, text, text);

CREATE OR REPLACE FUNCTION postgresto.patch_json(
  p_schema text,
  p_table text,
  p_ids text[],
  p_path text[],
  p_value jsonb,
  p_column text DEFAULT 'jsondata',
  p_pk text DEFAULT 'id'
)
RETURNS integer
LANGUAGE plpgsql
VOLATILE
AS $function$
DECLARE
  v_schema text := btrim(p_schema);
  v_table text := btrim(p_table);
  v_column text := btrim(COALESCE(p_column, 'jsondata'));
  v_pk text := btrim(COALESCE(p_pk, 'id'));
  v_count integer := 0;
  v_ident text := '^[a-zA-Z_][a-zA-Z0-9_]*$';
  -- SQL NULL must become JSON null; otherwise jsonb_set returns NULL and
  -- the UPDATE replaces the whole jsonb column with NULL.
  v_value jsonb := COALESCE(p_value, 'null'::jsonb);
BEGIN
  IF v_schema IS NULL OR v_schema = '' THEN
    RAISE EXCEPTION 'schema name is required';
  END IF;
  IF v_table IS NULL OR v_table = '' THEN
    RAISE EXCEPTION 'table name is required';
  END IF;
  IF v_column IS NULL OR v_column = '' THEN
    RAISE EXCEPTION 'column name is required';
  END IF;
  IF v_pk IS NULL OR v_pk = '' THEN
    RAISE EXCEPTION 'primary key column is required';
  END IF;
  IF v_schema !~ v_ident THEN
    RAISE EXCEPTION 'invalid schema name: %', v_schema;
  END IF;
  IF v_table !~ v_ident THEN
    RAISE EXCEPTION 'invalid table name: %', v_table;
  END IF;
  IF v_column !~ v_ident THEN
    RAISE EXCEPTION 'invalid column name: %', v_column;
  END IF;
  IF v_pk !~ v_ident THEN
    RAISE EXCEPTION 'invalid primary key column: %', v_pk;
  END IF;
  IF p_ids IS NULL OR cardinality(p_ids) = 0 THEN
    RETURN 0;
  END IF;
  IF p_path IS NULL OR cardinality(p_path) = 0 THEN
    RAISE EXCEPTION 'json path must contain at least one key';
  END IF;
  IF EXISTS (
    SELECT 1 FROM unnest(p_path) AS path_key(key)
    WHERE path_key.key IS NULL OR btrim(path_key.key) = ''
  ) THEN
    RAISE EXCEPTION 'json path keys must be non-empty';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.tables
    WHERE table_schema = v_schema
      AND table_name = v_table
      AND table_type = 'BASE TABLE'
  ) THEN
    RAISE EXCEPTION 'table %.% does not exist or is not a base table', v_schema, v_table;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = v_schema
      AND table_name = v_table
      AND column_name = v_column
      AND udt_name = 'jsonb'
  ) THEN
    RAISE EXCEPTION 'column %.%.% must exist and be jsonb', v_schema, v_table, v_column;
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = v_schema
      AND table_name = v_table
      AND column_name = v_pk
  ) THEN
    RAISE EXCEPTION 'primary key column %.%.% does not exist', v_schema, v_table, v_pk;
  END IF;

  EXECUTE format(
    'UPDATE %I.%I
        SET %I = jsonb_set(COALESCE(%I, ''{}''::jsonb), $1, $2, true)
      WHERE %I::text = ANY ($3)',
    v_schema,
    v_table,
    v_column,
    v_column,
    v_pk
  )
  USING p_path, v_value, p_ids;

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$function$;
