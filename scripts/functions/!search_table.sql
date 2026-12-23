--liquibase formatted sql
--changeset postgresto:docs_search_table runOnChange:true runInTransaction:true splitStatements:true logicalFilePath:schema/cumulative_changelog.xml
-- Create this before SQL-language search functions, which validate relation references on creation.

CREATE TABLE IF NOT EXISTS postgresto.search (
  "table" text NOT NULL,
  id text NOT NULL,
  "index" tsvector NOT NULL,
  updated_at timestamptz,
  PRIMARY KEY ("table", id)
);

CREATE INDEX IF NOT EXISTS idx_search_index_gin
  ON postgresto.search USING GIN ("index");

DROP INDEX IF EXISTS postgresto.search_table_indexed_at_idx;

--changeset postgresto:docs_search_table_migrate_updated_at runInTransaction:true splitStatements:true logicalFilePath:schema/cumulative_changelog.xml
--preconditions onFail:MARK_RAN
--precondition-sql-check expectedResult:1 SELECT CASE WHEN EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'postgresto' AND table_name = 'search' AND column_name = 'indexed_at') AND NOT EXISTS (SELECT 1 FROM information_schema.columns WHERE table_schema = 'postgresto' AND table_name = 'search' AND column_name = 'updated_at') THEN 1 ELSE 0 END
-- Previous indexed_at values are index-run times, so force source refreshes.
ALTER TABLE postgresto.search RENAME COLUMN indexed_at TO updated_at;
ALTER TABLE postgresto.search ALTER COLUMN updated_at DROP DEFAULT;
UPDATE postgresto.search SET updated_at = '-infinity';

--changeset postgresto:docs_search_table_updated_at_index runOnChange:true runInTransaction:true splitStatements:true logicalFilePath:schema/cumulative_changelog.xml
CREATE INDEX IF NOT EXISTS search_table_updated_at_idx
  ON postgresto.search ("table", updated_at DESC);
