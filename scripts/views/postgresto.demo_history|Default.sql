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
      "What": {
        "path": "jsondata->>$operationType",
        "type": "text",
        "visible": true,
        "orderList": 2
      },
      "When": {
        "path": "jsondata->>$transactionDate",
        "type": "datetime",
        "visible": true,
        "orderList": 1
      },
      "char": {
        "path": "jsondata->>char",
        "type": "text",
        "visible": true,
        "orderList": 5
      },
      "date": {
        "path": "jsondata->>date",
        "type": "date",
        "visible": true,
        "orderList": 16
      },
      "json": {
        "path": "jsondata->>json",
        "type": "text",
        "visible": true,
        "orderList": 27
      },
      "real": {
        "path": "jsondata->>real",
        "type": "number",
        "visible": true,
        "orderList": 13
      },
      "text": {
        "path": "jsondata->>text",
        "type": "text",
        "visible": true,
        "orderList": 7
      },
      "time": {
        "path": "jsondata->>time",
        "type": "text",
        "visible": true,
        "orderList": 17
      },
      "uuid": {
        "path": "jsondata->>uuid",
        "type": "text",
        "visible": true,
        "orderList": 21
      },
      "bytea": {
        "path": "jsondata->>bytea",
        "type": "text",
        "visible": true,
        "orderList": 22
      },
      "jsonb": {
        "path": "jsondata->>jsonb",
        "type": "text",
        "visible": true,
        "orderList": 29
      },
      "money": {
        "path": "jsondata->>money",
        "type": "number",
        "visible": true,
        "orderList": 8
      },
      "bigint": {
        "path": "jsondata->>bigint",
        "type": "number",
        "visible": true,
        "orderList": 11
      },
      "parent": {
        "path": "jsondata->>parent",
        "type": "text",
        "visible": true,
        "orderList": 4
      },
      "boolean": {
        "path": "jsondata->>boolean",
        "type": "boolean",
        "visible": true,
        "orderList": 15
      },
      "integer": {
        "path": "jsondata->>integer",
        "type": "number",
        "visible": true,
        "orderList": 9
      },
      "numeric": {
        "path": "jsondata->>numeric",
        "type": "number",
        "visible": true,
        "orderList": 12
      },
      "varchar": {
        "path": "jsondata->>varchar",
        "type": "text",
        "visible": true,
        "orderList": 6
      },
      "interval": {
        "path": "jsondata->>interval",
        "type": "text",
        "visible": true,
        "orderList": 20
      },
      "smallint": {
        "path": "jsondata->>smallint",
        "type": "number",
        "visible": true,
        "orderList": 10
      },
      "json text": {
        "path": "jsondata->>json text",
        "type": "text",
        "visible": true,
        "orderList": 28
      },
      "record_id": {
        "path": "jsondata->>id",
        "type": "text",
        "visible": true,
        "orderList": 3
      },
      "timestamp": {
        "path": "jsondata->>timestamp",
        "type": "datetime",
        "visible": true,
        "orderList": 18
      },
      "created at": {
        "path": "jsondata->>created at",
        "type": "datetime",
        "visible": true,
        "orderList": 24
      },
      "created by": {
        "path": "jsondata->>created by",
        "type": "text",
        "visible": true,
        "orderList": 23
      },
      "jsonb text": {
        "path": "jsondata->>jsonb text",
        "type": "text",
        "visible": true,
        "orderList": 30
      },
      "updated at": {
        "path": "jsondata->>updated at",
        "type": "datetime",
        "visible": true,
        "orderList": 25
      },
      "updated by": {
        "path": "jsondata->>updated by",
        "type": "text",
        "visible": true,
        "orderList": 26
      },
      "timestamptz": {
        "path": "jsondata->>timestamptz",
        "type": "datetime",
        "visible": true,
        "orderList": 19
      },
      "double precision": {
        "path": "jsondata->>double precision",
        "type": "number",
        "visible": true,
        "orderList": 14
      }
    },
    "sorting": [
      {
        "field": "jsondata->>$transactionDate",
        "order": "desc"
      }
    ]
  }
  $json$::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  jsondata = EXCLUDED.jsondata;
