
/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental and Fleet Management
  Script:       04_archive_log.sql
*/


/*
  Why archive logging cannot be enabled for a single PDB:
  Redo logs and archive log writing are managed at the container database (CDB) level by
  shared background processes (such as LGWR and ARCn) across all pluggable databases.
  Because PDBs do not maintain independent online redo log streams, archive logging is a
  CDB-wide setting requiring SYSDBA privileges at CDB$ROOT and a restart of the full CDB.
*/
WHENEVER SQLERROR EXIT SQL.SQLCODE;

ALTER SESSION SET CONTAINER = CDB$ROOT;
ARCHIVE LOG LIST;
SELECT LOG_MODE FROM V$DATABASE;

-- Local installation only: switch CDB to ARCHIVELOG mode and reopen CDB + PDBs

SHUTDOWN IMMEDIATE;
STARTUP MOUNT;
ALTER DATABASE ARCHIVELOG;
ALTER DATABASE OPEN;
ALTER PLUGGABLE DATABASE ALL OPEN;

ARCHIVE LOG LIST;
SELECT LOG_MODE FROM V$DATABASE;