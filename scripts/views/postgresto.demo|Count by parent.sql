--liquibase formatted sql
--changeset framework:seed-view-cf039ec020 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.demo|Count by parent',
  $json$
  {
    "table": "demo",
    "schema": "postgresto",
    "columns": {
      "Count": {
        "path": "count()",
        "type": "number",
        "visible": true,
        "orderList": 2,
        "textColor": "#4a148c",
        "backgroundColor": "#f9ff9e"
      },
      "parent": {
        "path": "parent",
        "type": "text",
        "label": "parent",
        "visible": true,
        "orderList": 1
      }
    },
    "filters": {
      "filterPane": null,
      "quickSearch": "",
      "preliminaryFilter": []
    },
    "sorting": [
      {
        "field": "count()",
        "order": "desc"
      }
    ]
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
