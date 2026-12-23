--liquibase formatted sql
--changeset postgresto:docs_mandatory_tables runOnChange:true runInTransaction:true splitStatements:true logicalFilePath:schema/cumulative_changelog.xml
-- Framework tables always live in postgresto; only table names come from .env.
-- Substituted by Liquibase changelog parameters (see applyLiquibase*.sh).
-- Schema is ensured by create_schema.sql (Liquibase) before this file.

CREATE TABLE IF NOT EXISTS postgresto.config (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz,
  updated_at timestamptz,
  created_by text NULL,
  updated_by text NULL
);

CREATE TABLE IF NOT EXISTS postgresto.menu (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz,
  updated_at timestamptz,
  created_by text NULL,
  updated_by text NULL
);

CREATE TABLE IF NOT EXISTS postgresto.view (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz,
  updated_at timestamptz,
  created_by text NULL,
  updated_by text NULL
);

CREATE TABLE IF NOT EXISTS postgresto.systeminfo (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  created_by text,
  updated_by text
);

CREATE TABLE IF NOT EXISTS postgresto.serverinfo (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb,
  created_at timestamptz DEFAULT now(),
  updated_at timestamptz DEFAULT now(),
  created_by text,
  updated_by text
);

-- History snapshots (written by postgresto.history_log_changes). Search has no history.
CREATE TABLE IF NOT EXISTS postgresto.config_history (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE IF NOT EXISTS postgresto.menu_history (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb
);

CREATE TABLE IF NOT EXISTS postgresto.view_history (
  id text PRIMARY KEY,
  jsondata jsonb NOT NULL DEFAULT '{}'::jsonb
);
