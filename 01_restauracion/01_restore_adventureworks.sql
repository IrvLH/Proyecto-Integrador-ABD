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
GO

DECLARE @BackupPath2 nvarchar(4000) = N'C:\SQLBackups\AdventureWorks2014.bak';
DECLARE @DataPath2 nvarchar(4000) = N'C:\SQLData\AdventureWorks2014_Data.mdf';
DECLARE @LogPath2 nvarchar(4000) = N'C:\SQLData\AdventureWorks2014_Log.ldf';
DECLARE @DatabaseName2 sysname = N'AdventureWorks2014';
DECLARE @LogicalDataName2 sysname = N'AdventureWorks2014_Data';
DECLARE @LogicalLogName2 sysname = N'AdventureWorks2014_Log';
DECLARE @Sql2 nvarchar(max);

IF DB_ID(@DatabaseName2) IS NOT NULL
BEGIN
    SET @Sql2 = N'ALTER DATABASE ' + QUOTENAME(@DatabaseName2) + N' SET SINGLE_USER WITH ROLLBACK IMMEDIATE;';
    EXEC sys.sp_executesql @Sql2;
END;

SET @Sql2 = N'RESTORE DATABASE ' + QUOTENAME(@DatabaseName2) +
    N' FROM DISK = @p WITH FILE = 1, REPLACE, RECOVERY, CHECKSUM, STATS = 5' +
    N' , MOVE @logicalData TO @dataPath, MOVE @logicalLog TO @logPath;';

EXEC sys.sp_executesql
    @Sql2,
    N'@p nvarchar(4000), @logicalData sysname, @logicalLog sysname, @dataPath nvarchar(4000), @logPath nvarchar(4000)',
    @p = @BackupPath2,
    @logicalData = @LogicalDataName2,
    @logicalLog = @LogicalLogName2,
    @dataPath = @DataPath2,
    @logPath = @LogPath2;

ALTER DATABASE AdventureWorks2014 SET MULTI_USER;
GO

DBCC CHECKDB (N'AdventureWorks2014') WITH NO_INFOMSGS;
GO