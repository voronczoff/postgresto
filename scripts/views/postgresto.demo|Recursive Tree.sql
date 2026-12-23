--liquibase formatted sql
--changeset framework:seed-view-9359861db3 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.demo|Recursive Tree',
  $json$
  {
    "tree": {
      "levels": [
        {
          "id": "pk",
          "name": "l",
          "table": "demo",
          "parent": "p"
        }
      ],
      "showTree": true,
      "breadcrumbLabel": "both"
    },
    "table": "demo",
    "schema": "postgresto",
    "columns": {
      "l": {
        "path": "text",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 7
      },
      "p": {
        "link": "demo",
        "path": "parent",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 5
      },
      "id": {
        "path": "id",
        "type": "text",
        "locked": true,
        "visible": true,
        "orderList": 1
      },
      "pk": {
        "path": "[fields[\"id\"], fields[\"id2\"], fields[\"id3\"]].filter(value => value != null && value !== \"\").join(\"|\")",
        "type": "boolean",
        "align": "center",
        "locked": true,
        "visible": true,
        "orderList": 4,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "id2": {
        "path": "id2",
        "type": "number",
        "locked": true,
        "visible": true,
        "orderList": 2
      },
      "id3": {
        "path": "id3",
        "type": "boolean",
        "locked": true,
        "visible": true,
        "orderList": 3
      },
      "Path": {
        "path": "Path",
        "type": "tree-auto",
        "width": 280,
        "locked": false,
        "visible": false,
        "orderList": 9
      },
      "Level": {
        "path": "Level",
        "type": "tree-auto",
        "width": 72,
        "locked": false,
        "visible": false,
        "orderList": 8
      },
      "node key": {
        "path": "String(fields.id ?? '') + '|' + String(fields.id2 ?? '') + '|' + String(fields.id3 ?? '')",
        "type": "calculated",
        "locked": true,
        "visible": false,
        "orderList": 10
      },
      "jsondata level": {
        "path": "jsondata->level",
        "type": "number",
        "locked": false,
        "visible": false,
        "orderList": 6
      }
    },
    "filters": {
      "quickSearch": "",
      "preliminaryFilter": []
    },
    "sorting": [
      {
        "field": "id",
        "order": "asc"
      }
    ],
    "pokeMenu": true,
    "rowcount": true,
    "selector": true,
    "pkOverride": "id|id2|id3"
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
