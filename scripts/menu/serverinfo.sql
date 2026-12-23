--liquibase formatted sql
--changeset framework:seed-menu-f96dbe527e runOnChange:true splitStatements:false
INSERT INTO postgresto.menu
  (id, jsondata)
VALUES (
  'serverinfo',
  $json$
  {
    "icon": "InfoOutlined",
    "view": "postgresto.serverinfo|Default",
    "label": "Serverinfo",
    "parent": "system_tables",
    "priority": 4
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
