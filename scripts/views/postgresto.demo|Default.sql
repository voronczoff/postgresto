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
      "jsonb": {
        "path": "jsonb",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 26,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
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
        "visible": true,
        "orderList": 22,
        "backgroundColor": "#ebebeb"
      },
      "created by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 21,
        "backgroundColor": "#ebebeb"
      },
      "jsonb char": {
        "path": "jsonb->>char",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 31,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb city": {
        "path": "jsonb->>city",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 32,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb date": {
        "path": "jsonb->>date",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 33,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb note": {
        "path": "jsonb->>note",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 42,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb real": {
        "path": "jsonb->real",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 46,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb text": {
        "path": "jsonb->>status",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 27
      },
      "jsonb time": {
        "path": "jsonb->>time",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 51,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb uuid": {
        "path": "jsonb->>uuid",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 54,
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
        "visible": true,
        "orderList": 24,
        "backgroundColor": "#ebebeb"
      },
      "jsonb bytea": {
        "path": "jsonb->>bytea",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 30,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb money": {
        "path": "jsonb->>money",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 41,
        "textColor": "#000000",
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
      "jsonb bigint": {
        "path": "jsonb->bigint",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 28,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb editor": {
        "path": "jsonb->>editor",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 35,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb number": {
        "path": "jsonb->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 43,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb text 2": {
        "path": "jsonb->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 50,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb boolean": {
        "path": "jsonb->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 29,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb integer": {
        "path": "jsonb->integer",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 36,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb numeric": {
        "path": "jsonb->numeric",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 44,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb varchar": {
        "path": "jsonb->>varchar",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 55,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb interval": {
        "path": "jsonb->>interval",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 37,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb priority": {
        "path": "jsonb->priority",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 45,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb revision": {
        "path": "jsonb->revision",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 48,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb smallint": {
        "path": "jsonb->smallint",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 49,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb last note": {
        "path": "jsonb->>last_note",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 40,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb recreated": {
        "path": "jsonb->recreated",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 47,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb timestamp": {
        "path": "jsonb->>timestamp",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 52,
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
      "jsonb json sample": {
        "path": "jsonb->json->>sample",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 38,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb timestamptz": {
        "path": "jsonb->>timestamptz",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 53,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb jsonb sample": {
        "path": "jsonb->jsonb->>sample",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 39,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb double precision": {
        "path": "jsonb->double_precision",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 34,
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
    "selector": true
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
