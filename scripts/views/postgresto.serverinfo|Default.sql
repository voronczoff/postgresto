--liquibase formatted sql
--changeset framework:seed-view-e938c6a5a7 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.serverinfo|Default',
  $json$
  {
    "table": "serverinfo",
    "schema": "postgresto",
    "columns": {
      "id": {
        "path": "id",
        "type": "text",
        "locked": true,
        "visible": true,
        "orderList": 1
      },
      "label": {
        "path": "jsondata->>label",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 6,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "pinned": {
        "path": "jsondata->pinned",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 7,
        "textColor": "#000000",
        "searchable": false,
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "jsondata": {
        "path": "jsondata",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": false,
        "orderList": 9,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "saved At": {
        "path": "jsondata->>savedAt",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 8,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "created_at": {
        "path": "created_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 2
      },
      "created_by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 4
      },
      "updated_at": {
        "path": "updated_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 3
      },
      "updated_by": {
        "path": "updated_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 5
      }
    },
    "filters": {
      "preliminaryFilter": [],
      "preliminaryQuickSearch": ""
    },
    "sorting": [
      {
        "field": "id",
        "order": "desc"
      }
    ],
    "pokeMenu": true,
    "rowcount": true,
    "selector": true,
    "fieldInfo": true,
    "fieldInfoHistory": true
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
