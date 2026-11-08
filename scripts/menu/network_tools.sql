--liquibase formatted sql
--changeset framework:seed-menu-network_tools runOnChange:true splitStatements:false
INSERT INTO postgresto.menu
  (id, jsondata)
VALUES (
  'network_tools',
  $json$
  {
    "icon": "NetworkCheck",
    "view": "/pages/network_tools",
    "label": "Network Tools",
    "parent": "tools",
    "priority": 5
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
