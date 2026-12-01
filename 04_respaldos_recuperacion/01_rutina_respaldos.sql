USE master;
GO

DECLARE @DatabaseName sysname = N'AdventureWorks2014';
DECLARE @BackupDirectory nvarchar(4000) = N'C:\SQLBackups\';
DECLARE @Stamp varchar(30) = CONVERT(char(8), GETDATE(), 112) + '_' +
    REPLACE(CONVERT(char(8), GETDATE(), 108), ':', '');
DECLARE @FullFile nvarchar(4000) = @BackupDirectory + @DatabaseName + N'_FULL_' + @Stamp + N'.bak';
DECLARE @DiffFile nvarchar(4000) = @BackupDirectory + @DatabaseName + N'_DIFF_' + @Stamp + N'.bak';
DECLARE @LogFile nvarchar(4000) = @BackupDirectory + @DatabaseName + N'_LOG_' + @Stamp + N'.trn';
DECLARE @Sql nvarchar(max);

IF DB_ID(@DatabaseName) IS NULL
    THROW 50001, 'La base de datos AdventureWorks2014 no existe.', 1;

SET @Sql = N'ALTER DATABASE ' + QUOTENAME(@DatabaseName) + N' SET RECOVERY FULL;';
EXEC sys.sp_executesql @Sql;

SET @Sql = N'BACKUP DATABASE ' + QUOTENAME(@DatabaseName) +
    N' TO DISK = @file WITH INIT, COMPRESSION, CHECKSUM, STATS = 5;';
EXEC sys.sp_executesql @Sql, N'@file nvarchar(4000)', @file = @FullFile;

SET @Sql = N'BACKUP DATABASE ' + QUOTENAME(@DatabaseName) +
    N' TO DISK = @file WITH DIFFERENTIAL, INIT, COMPRESSION, CHECKSUM, STATS = 5;';
EXEC sys.sp_executesql @Sql, N'@file nvarchar(4000)', @file = @DiffFile;

SET @Sql = N'BACKUP LOG ' + QUOTENAME(@DatabaseName) +
    N' TO DISK = @file WITH INIT, COMPRESSION, CHECKSUM, STATS = 5;';
EXEC sys.sp_executesql @Sql, N'@file nvarchar(4000)', @file = @LogFile;

RESTORE VERIFYONLY FROM DISK = @FullFile WITH CHECKSUM;
RESTORE VERIFYONLY FROM DISK = @DiffFile WITH CHECKSUM;
RESTORE VERIFYONLY FROM DISK = @LogFile WITH CHECKSUM;

SELECT
    @FullFile AS RespaldoCompleto,
    @DiffFile AS RespaldoDiferencial,
    @LogFile AS RespaldoLog;
GO