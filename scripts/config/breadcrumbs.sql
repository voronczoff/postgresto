--liquibase formatted sql
--changeset framework:seed-config-c251af3318 runOnChange:true splitStatements:false
INSERT INTO postgresto.config
  (id, jsondata)
VALUES (
  'breadcrumbs',
  $json$
  {
    "breadcrumbs": {
      "paddingPx": 10,
      "showMenuItemIcon": false
    }
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
