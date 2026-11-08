--liquibase formatted sql
--changeset framework:seed-menu-55b44bce21 runOnChange:true splitStatements:false
INSERT INTO postgresto.menu
  (id, jsondata)
VALUES (
  'pg_stat_activity',
  $json$
  {
    "icon": "ListAlt",
    "view": "/pages/server_info?tab=dbms&section=pg_stat_activity",
    "label": "pg_stat_activity",
    "parent": "db_info",
    "priority": 0
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
