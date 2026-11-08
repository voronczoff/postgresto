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
        "locked": true,
        "visible": true,
        "orderList": 5
      },
      "char": {
        "path": "char",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 10
      },
      "date": {
        "path": "date",
        "type": "date",
        "locked": false,
        "visible": true,
        "orderList": 16
      },
      "json": {
        "path": "json",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 25
      },
      "real": {
        "path": "real",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 13,
        "searchable": false
      },
      "text": {
        "path": "text",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 8
      },
      "time": {
        "path": "time",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 17,
        "searchable": false
      },
      "uuid": {
        "path": "uuid",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 21,
        "searchable": false
      },
      "bytea": {
        "path": "bytea",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 22,
        "searchable": false
      },
      "jsonb": {
        "path": "jsonb",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 27
      },
      "money": {
        "path": "money",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 7,
        "searchable": false,
        "outputFormat": "#,##0.##",
        "backgroundColor": "#a2ff80"
      },
      "bigint": {
        "path": "bigint",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 12,
        "textColor": "#ef0b0b",
        "searchable": false
      },
      "parent": {
        "link": "demo/id",
        "path": "parent",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 6
      },
      "boolean": {
        "path": "boolean",
        "type": "boolean",
        "locked": false,
        "visible": true,
        "orderList": 15
      },
      "integer": {
        "path": "integer",
        "type": "number",
        "align": "left",
        "width": 66,
        "locked": false,
        "visible": true,
        "orderList": 2,
        "searchable": false,
        "outputFormat": "00000"
      },
      "numeric": {
        "path": "numeric",
        "type": "number",
        "align": "left",
        "width": 0,
        "locked": false,
        "visible": true,
        "orderList": 1,
        "searchable": false
      },
      "varchar": {
        "path": "varchar",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 9
      },
      "interval": {
        "path": "interval",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 20,
        "searchable": false
      },
      "smallint": {
        "path": "smallint",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 11,
        "searchable": false
      },
      "json text": {
        "path": "json->>city",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 26
      },
      "timestamp": {
        "path": "timestamp",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 18
      },
      "created at": {
        "path": "created_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 3,
        "outputFormat": "yyyy-MM-dd'T'HH:mm:ss.SSSXXX",
        "backgroundColor": "#ebebeb"
      },
      "created by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 23,
        "backgroundColor": "#ebebeb"
      },
      "jsonb text": {
        "path": "jsonb->>status",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 28
      },
      "updated at": {
        "path": "updated_at",
        "type": "datetime",
        "width": 190,
        "locked": false,
        "visible": true,
        "orderList": 4,
        "outputFormat": "yyyy-MM-dd HH:mm:ss.SSSSSS",
        "backgroundColor": "#ebebeb"
      },
      "updated by": {
        "path": "updated_by",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 24,
        "backgroundColor": "#ebebeb"
      },
      "timestamptz": {
        "path": "timestamptz",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 19
      },
      "double precision": {
        "path": "double_precision",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 14,
        "searchable": false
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
