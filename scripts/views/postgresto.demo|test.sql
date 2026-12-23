--liquibase formatted sql
--changeset framework:seed-view-2d95fa8a90 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.demo|test',
  $json$
  {
    "table": "demo",
    "schema": "postgresto",
    "columns": {
      "id": {
        "path": "id",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 2
      },
      "id2": {
        "path": "id2",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 3
      },
      "id3": {
        "path": "id3",
        "type": "boolean",
        "locked": false,
        "visible": true,
        "orderList": 4
      },
      "text": {
        "path": "text",
        "type": "text",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 7
      },
      "varchar": {
        "path": "varchar",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 6
      },
      "created at": {
        "path": "created_at",
        "type": "datetime",
        "locked": false,
        "visible": false,
        "orderList": 17,
        "backgroundColor": "#ebebeb"
      },
      "created by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 15,
        "backgroundColor": "#ebebeb"
      },
      "updated at": {
        "path": "updated_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 1,
        "backgroundColor": "#ebebeb"
      },
      "updated by": {
        "path": "updated_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 18,
        "backgroundColor": "#ebebeb"
      },
      "jsonb array": {
        "path": "jsonb->array",
        "type": "array",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 16,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "composite_pk": {
        "path": "[fields[\"id\"], fields[\"id2\"], fields[\"id3\"]].filter(value => value != null && value !== \"\").join(\"|\")",
        "type": "calculated",
        "align": "left",
        "locked": true,
        "visible": true,
        "orderList": 5,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "jsonb object text": {
        "path": "jsonb->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 14,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object number": {
        "path": "jsonb->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": false,
        "orderList": 9,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object datetime": {
        "path": "jsonb->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 8,
        "textColor": "#000000",
        "outputFormat": "yyyy-MM-dd'T'HH:mm:ss.SSSXXX",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object date": {
        "path": "jsonb->object->object->>date",
        "type": "date",
        "align": "center",
        "locked": false,
        "visible": false,
        "orderList": 10,
        "textColor": "#000000",
        "outputFormat": "MMMM d, yyyy",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object number": {
        "path": "jsonb->object->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": false,
        "orderList": 12,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object datetime": {
        "path": "jsonb->object->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 11,
        "textColor": "#000000",
        "outputFormat": "EEEE, MMMM d, yyyy hh:mm a",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object object text": {
        "path": "jsonb->object->object->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 13,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      }
    },
    "filters": {
      "preliminaryFilter": [],
      "preliminaryQuickSearch": ""
    },
    "sorting": [
      {
        "field": "id",
        "order": "asc"
      },
      {
        "field": "id2",
        "order": "asc"
      },
      {
        "field": "id3",
        "order": "asc"
      }
    ],
    "pokeMenu": true,
    "rowcount": true,
    "selector": true
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
