--liquibase formatted sql
--changeset framework:seed-view-bc770f49e6 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.demo|Default',
  $json$
  {
    "table": "demo",
    "schema": "postgresto",
    "columns": {
      "id": {
        "path": "id",
        "type": "text",
        "locked": true,
        "visible": true,
        "orderList": 1
      },
      "char": {
        "path": "char",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 3
      },
      "date": {
        "path": "date",
        "type": "date",
        "locked": false,
        "visible": true,
        "orderList": 14
      },
      "real": {
        "path": "real",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 11,
        "searchable": false,
        "outputFormat": "#,##0.##"
      },
      "text": {
        "path": "text",
        "type": "text",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 5
      },
      "time": {
        "path": "time",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 15,
        "searchable": false
      },
      "uuid": {
        "path": "uuid",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 19,
        "searchable": false
      },
      "bytea": {
        "path": "bytea",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 20,
        "searchable": false
      },
      "money": {
        "path": "money",
        "type": "number",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 6,
        "searchable": false,
        "backgroundColor": "#a2ff80"
      },
      "bigint": {
        "path": "bigint",
        "type": "number",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 9,
        "textColor": "#ef0b0b",
        "searchable": false
      },
      "parent": {
        "link": "demo/id",
        "path": "parent",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 2
      },
      "boolean": {
        "path": "boolean",
        "type": "boolean",
        "locked": false,
        "visible": true,
        "orderList": 13
      },
      "integer": {
        "path": "integer",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 7,
        "searchable": false,
        "outputFormat": "#"
      },
      "numeric": {
        "path": "numeric",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 10,
        "searchable": false,
        "outputFormat": "# ##0.00000"
      },
      "varchar": {
        "path": "varchar",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 4
      },
      "interval": {
        "path": "interval",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 18,
        "searchable": false
      },
      "smallint": {
        "path": "smallint",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 8,
        "searchable": false,
        "outputFormat": "0000"
      },
      "timestamp": {
        "path": "timestamp",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 16,
        "outputFormat": "yyyy-MM-dd HH:mm:ss.SSSSSS"
      },
      "created at": {
        "path": "created_at",
        "type": "datetime",
        "locked": false,
        "visible": false,
        "orderList": 22,
        "backgroundColor": "#ebebeb"
      },
      "created by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 21,
        "backgroundColor": "#ebebeb"
      },
      "jsonb date": {
        "path": "jsonb->>date",
        "type": "date",
        "align": "left",
        "orderList": 28,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb text": {
        "path": "jsonb->>text",
        "type": "text",
        "align": "left",
        "orderList": 25,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "updated at": {
        "path": "updated_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 23,
        "backgroundColor": "#ebebeb"
      },
      "updated by": {
        "path": "updated_by",
        "type": "text",
        "locked": false,
        "visible": false,
        "orderList": 24,
        "backgroundColor": "#ebebeb"
      },
      "jsonb array": {
        "path": "jsonb->array",
        "type": "array",
        "align": "left",
        "visible": false,
        "orderList": 41,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "timestamptz": {
        "path": "timestamptz",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 17,
        "outputFormat": "yyyy-MM-dd'T'HH:mm:ss.SSSXXX"
      },
      "jsonb number": {
        "path": "jsonb->number",
        "type": "number",
        "align": "right",
        "orderList": 26,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb boolean": {
        "path": "jsonb->boolean",
        "type": "boolean",
        "align": "center",
        "orderList": 27,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb datetime": {
        "path": "jsonb->>datetime",
        "type": "datetime",
        "align": "left",
        "orderList": 29,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "double precision": {
        "path": "double_precision",
        "type": "number",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 12,
        "searchable": false,
        "outputFormat": "0.00E0"
      },
      "jsonb object date": {
        "path": "jsonb->object->>date",
        "type": "datetime",
        "align": "left",
        "orderList": 31,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object text": {
        "path": "jsonb->object->>text",
        "type": "text",
        "align": "left",
        "orderList": 40,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object number": {
        "path": "jsonb->object->number",
        "type": "number",
        "align": "right",
        "orderList": 33,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object boolean": {
        "path": "jsonb->object->boolean",
        "type": "boolean",
        "align": "center",
        "orderList": 30,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object datetime": {
        "path": "jsonb->object->>datetime",
        "type": "datetime",
        "align": "left",
        "orderList": 32,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object date": {
        "path": "jsonb->object->object->>date",
        "type": "datetime",
        "align": "left",
        "orderList": 35,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object text": {
        "path": "jsonb->object->object->>text",
        "type": "text",
        "align": "left",
        "orderList": 39,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object number": {
        "path": "jsonb->object->object->number",
        "type": "number",
        "align": "right",
        "orderList": 37,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object boolean": {
        "path": "jsonb->object->object->boolean",
        "type": "boolean",
        "align": "center",
        "orderList": 34,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object object datetime": {
        "path": "jsonb->object->object->>datetime",
        "type": "datetime",
        "align": "left",
        "orderList": 36,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object object text": {
        "path": "jsonb->object->object->object->>text",
        "type": "text",
        "align": "left",
        "orderList": 38,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      }
    },
    "filters": {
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
    "pkOverride": ""
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
