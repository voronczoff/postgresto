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
      "char": {
        "path": "char",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 7
      },
      "date": {
        "path": "date",
        "type": "date",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 18,
        "outputFormat": "yyyy-MM-dd"
      },
      "real": {
        "path": "real",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 16,
        "searchable": false,
        "outputFormat": "#,##0.##"
      },
      "text": {
        "path": "text",
        "type": "text",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 9
      },
      "time": {
        "path": "time",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 19,
        "searchable": false
      },
      "uuid": {
        "path": "uuid",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 23,
        "searchable": false
      },
      "bytea": {
        "path": "bytea",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 24,
        "searchable": false
      },
      "money": {
        "path": "money",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 11,
        "searchable": false,
        "backgroundColor": "#a2ff80"
      },
      "bigint": {
        "path": "bigint",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 14,
        "textColor": "#ef0b0b",
        "searchable": false
      },
      "parent": {
        "link": "demo",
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
        "orderList": 10
      },
      "integer": {
        "path": "integer",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 12,
        "searchable": false,
        "outputFormat": "#"
      },
      "numeric": {
        "path": "numeric",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 15,
        "searchable": false,
        "outputFormat": "# ##0.00000"
      },
      "varchar": {
        "path": "varchar",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 8
      },
      "interval": {
        "path": "interval",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 22,
        "searchable": false
      },
      "smallint": {
        "path": "smallint",
        "type": "number",
        "locked": false,
        "visible": true,
        "orderList": 13,
        "searchable": false,
        "outputFormat": "0000"
      },
      "timestamp": {
        "path": "timestamp",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 20,
        "outputFormat": "MM/dd/yyyy HH:mm:ss.SSS"
      },
      "created at": {
        "path": "created_at",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 43,
        "backgroundColor": "#ebebeb"
      },
      "created by": {
        "path": "created_by",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 42,
        "backgroundColor": "#ebebeb"
      },
      "jsonb date": {
        "path": "jsonb->>date",
        "type": "date",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 28,
        "textColor": "#000000",
        "outputFormat": "yyyy/MM/dd",
        "backgroundColor": "#ffffff"
      },
      "jsonb text": {
        "path": "jsonb->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 25,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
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
        "visible": true,
        "orderList": 44,
        "backgroundColor": "#ebebeb"
      },
      "jsonb array": {
        "path": "jsonb->array",
        "type": "array",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 30,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "timestamptz": {
        "path": "timestamptz",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 21,
        "outputFormat": "yyyy-MM-dd'T'HH:mm:ss.SSSXXX"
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
      "jsonb number": {
        "path": "jsonb->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 26,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb boolean": {
        "path": "jsonb->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 27,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb datetime": {
        "path": "jsonb->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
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
        "orderList": 17,
        "searchable": false,
        "outputFormat": "0.00E0"
      },
      "jsonb object date": {
        "path": "jsonb->object->>date",
        "type": "date",
        "align": "center",
        "locked": false,
        "visible": false,
        "orderList": 33,
        "textColor": "#000000",
        "outputFormat": "dd.MM.yyyy",
        "backgroundColor": "#ffffff"
      },
      "jsonb object text": {
        "path": "jsonb->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 31,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object number": {
        "path": "jsonb->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": false,
        "orderList": 35,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object boolean": {
        "path": "jsonb->object->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": false,
        "orderList": 32,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object datetime": {
        "path": "jsonb->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 34,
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
        "orderList": 37,
        "textColor": "#000000",
        "outputFormat": "MMMM d, yyyy",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object text": {
        "path": "jsonb->object->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 41,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object number": {
        "path": "jsonb->object->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": false,
        "orderList": 39,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object boolean": {
        "path": "jsonb->object->object->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": false,
        "orderList": 36,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object object datetime": {
        "path": "jsonb->object->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": false,
        "orderList": 38,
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
        "orderList": 40,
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
