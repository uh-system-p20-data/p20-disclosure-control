/* Run read-only against Metrics_data to inventory current HGHF procedures and tables. */
USE Metrics_data;
SELECT SCHEMA_NAME(schema_id) AS SchemaName, name, create_date, modify_date
FROM sys.procedures
WHERE name LIKE 'sp_HGHF_Goal4D%' OR name LIKE '%Suppress%'
ORDER BY name;
SELECT TABLE_SCHEMA, TABLE_NAME FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE '%Goal4D%' OR TABLE_NAME LIKE '%Goal_4D%'
ORDER BY TABLE_SCHEMA,TABLE_NAME;
SELECT p.name AS ProcedureName, m.definition
FROM sys.procedures AS p JOIN sys.sql_modules AS m ON m.object_id=p.object_id
WHERE p.name LIKE 'sp_HGHF_Goal4D%';
