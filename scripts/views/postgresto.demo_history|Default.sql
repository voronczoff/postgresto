--liquibase formatted sql
--changeset framework:seed-view-c7609c63a9 runOnChange:true splitStatements:false
INSERT INTO postgresto.view
  (id, jsondata)
VALUES (
  'postgresto.demo_history|Default',
  $json$
  {
    "table": "demo_history",
    "schema": "postgresto",
    "columns": {
      "id": {
        "path": "id",
        "type": "text",
        "locked": true,
        "visible": true,
        "orderList": 3
      },
      "id2": {
        "path": "jsondata->>id2",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 4,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "id3": {
        "path": "jsondata->>id3",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 5,
        "textColor": "#000000",
        "outputFormat": "as is",
        "backgroundColor": "#ffffff"
      },
      "What": {
        "path": "jsondata->>$operationType",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 2
      },
      "When": {
        "path": "jsondata->>$transactionDate",
        "type": "datetime",
        "locked": false,
        "visible": true,
        "orderList": 1
      },
      "char": {
        "path": "jsondata->>char",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 12,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "date": {
        "path": "jsondata->>date",
        "type": "date",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 13,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "real": {
        "path": "jsondata->real",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 18,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "text": {
        "path": "jsondata->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 7,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "time": {
        "path": "jsondata->>time",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 20,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "uuid": {
        "path": "jsondata->>uuid",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 25,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "bytea": {
        "path": "jsondata->>bytea",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 16,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "money": {
        "path": "jsondata->>money",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 17,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "bigint": {
        "path": "jsondata->bigint",
        "type": "number",
        "align": "right",
        "width": 170,
        "locked": false,
        "visible": true,
        "orderList": 10,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "parent": {
        "path": "jsondata->>parent",
        "type": "text",
        "locked": false,
        "visible": true,
        "orderList": 6
      },
      "boolean": {
        "path": "jsondata->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 8,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "integer": {
        "path": "jsondata->integer",
        "type": "number",
        "align": "right",
        "width": 110,
        "locked": false,
        "visible": true,
        "orderList": 9,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "numeric": {
        "path": "jsondata->numeric",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 11,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "varchar": {
        "path": "jsondata->>varchar",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 26,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "interval": {
        "path": "jsondata->>interval",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 15,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "smallint": {
        "path": "jsondata->smallint",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 19,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "timestamp": {
        "path": "jsondata->>timestamp",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 21,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "created_at": {
        "path": "jsondata->>created_at",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 43,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "created_by": {
        "path": "jsondata->>created_by",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 44,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb date": {
        "path": "jsondata->jsonb->>date",
        "type": "date",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 29,
        "textColor": "#000000",
        "outputFormat": "dd.MM.yyyy",
        "backgroundColor": "#ffffff"
      },
      "jsonb text": {
        "path": "jsondata->jsonb->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 27,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "updated at": {
        "path": "jsondata->>updated_at",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 23,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "updated by": {
        "path": "jsondata->>updated_by",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 24,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "timestamptz": {
        "path": "jsondata->>timestamptz",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 22,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb number": {
        "path": "jsondata->jsonb->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 31,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb boolean": {
        "path": "jsondata->jsonb->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 28,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb datetime": {
        "path": "jsondata->jsonb->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 30,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "double precision": {
        "path": "jsondata->double_precision",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 14,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object date": {
        "path": "jsondata->jsonb->object->>date",
        "type": "date",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 33,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object text": {
        "path": "jsondata->jsonb->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 42,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object number": {
        "path": "jsondata->jsonb->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 35,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object boolean": {
        "path": "jsondata->jsonb->object->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 32,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object datetime": {
        "path": "jsondata->jsonb->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 34,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object date": {
        "path": "jsondata->jsonb->object->object->>date",
        "type": "date",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 37,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object text": {
        "path": "jsondata->jsonb->object->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 41,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object number": {
        "path": "jsondata->jsonb->object->object->number",
        "type": "number",
        "align": "right",
        "locked": false,
        "visible": true,
        "orderList": 39,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object boolean": {
        "path": "jsondata->jsonb->object->object->boolean",
        "type": "boolean",
        "align": "center",
        "locked": false,
        "visible": true,
        "orderList": 36,
        "textColor": "#000000",
        "searchable": false,
        "backgroundColor": "#ffffff"
      },
      "jsonb object object datetime": {
        "path": "jsondata->jsonb->object->object->>datetime",
        "type": "datetime",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 38,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      },
      "jsonb object object object text": {
        "path": "jsondata->jsonb->object->object->object->>text",
        "type": "text",
        "align": "left",
        "locked": false,
        "visible": true,
        "orderList": 40,
        "textColor": "#000000",
        "backgroundColor": "#ffffff"
      }
    },
    "filters": {
      "preliminaryFilter": []
    },
    "sorting": [
      {
        "field": "jsondata->>$transactionDate",
        "order": "desc"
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
