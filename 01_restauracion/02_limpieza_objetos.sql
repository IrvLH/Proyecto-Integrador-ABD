USE AdventureWorks2014;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

BEGIN TRANSACTION;

DECLARE @Sql nvarchar(max) = N'';

SELECT @Sql = @Sql +
    N'DROP ' +
    CASE o.type
        WHEN 'P' THEN N'PROCEDURE '
        WHEN 'V' THEN N'VIEW '
        WHEN 'FN' THEN N'FUNCTION '
        WHEN 'IF' THEN N'FUNCTION '
        WHEN 'TF' THEN N'FUNCTION '
        WHEN 'TR' THEN N'TRIGGER '
        WHEN 'SN' THEN N'SYNONYM '
        WHEN 'SO' THEN N'SEQUENCE '
    END +
    QUOTENAME(SCHEMA_NAME(o.schema_id)) + N'.' + QUOTENAME(o.name) + N';' + CHAR(10)
FROM sys.objects AS o
WHERE o.is_ms_shipped = 0
  AND o.name LIKE N'tmp[_]%'
  AND o.type IN ('P', 'V', 'FN', 'IF', 'TF', 'TR', 'SN', 'SO');

IF @Sql <> N''
    EXEC sys.sp_executesql @Sql;

SET @Sql = N'';

SELECT @Sql = @Sql +
    N'DROP TABLE ' + QUOTENAME(SCHEMA_NAME(t.schema_id)) + N'.' + QUOTENAME(t.name) + N';' + CHAR(10)
FROM sys.tables AS t
WHERE t.is_ms_shipped = 0
  AND t.name LIKE N'tmp[_]%';

IF @Sql <> N''
    EXEC sys.sp_executesql @Sql;

COMMIT TRANSACTION;

SELECT
    DB_NAME() AS BaseDeDatos,
    COUNT(*) AS ObjetosTemporalesRestantes
FROM sys.objects
WHERE is_ms_shipped = 0
  AND name LIKE N'tmp[_]%';
GO