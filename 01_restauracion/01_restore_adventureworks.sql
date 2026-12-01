USE master;
GO

DECLARE @BackupPath nvarchar(4000) = N'C:\SQLBackups\AdventureWorks2014.bak';
DECLARE @DataPath nvarchar(4000) = N'C:\SQLData\AdventureWorks2014_Data.mdf';
DECLARE @LogPath nvarchar(4000) = N'C:\SQLData\AdventureWorks2014_Log.ldf';
DECLARE @DatabaseName sysname = N'AdventureWorks2014';
DECLARE @LogicalDataName sysname = N'AdventureWorks2014_Data';
DECLARE @LogicalLogName sysname = N'AdventureWorks2014_Log';
DECLARE @Sql nvarchar(max);

RESTORE FILELISTONLY FROM DISK = @BackupPath;

IF DB_ID(@DatabaseName) IS NOT NULL
BEGIN
    SET @Sql = N'ALTER DATABASE ' + QUOTENAME(@DatabaseName) + N' SET SINGLE_USER WITH ROLLBACK IMMEDIATE;';
    EXEC sys.sp_executesql @Sql;
END;

SET @Sql = N'RESTORE DATABASE ' + QUOTENAME(@DatabaseName) +
    N' FROM DISK = @p WITH FILE = 1, REPLACE, RECOVERY, CHECKSUM, STATS = 5' +
    N', MOVE ' + QUOTENAME(@LogicalDataName,'''') + N' TO ' + QUOTENAME(@DataPath,'''') +
    N', MOVE ' + QUOTENAME(@LogicalLogName,'''') + N' TO ' + QUOTENAME(@LogPath,'''') + N';';

EXEC sys.sp_executesql
    @Sql,
    N'@p nvarchar(4000)',
    @p = @BackupPath;

IF DB_ID(@DatabaseName) IS NOT NULL
BEGIN
    SET @Sql = N'ALTER DATABASE ' + QUOTENAME(@DatabaseName) + N' SET MULTI_USER;';
    EXEC sys.sp_executesql @Sql;
END;

DBCC CHECKDB (N'AdventureWorks2014') WITH NO_INFOMSGS;
GO