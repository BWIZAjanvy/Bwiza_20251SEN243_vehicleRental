/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental and Fleet Management
  Script:       03_tablespaces.sql
*/

CREATE TABLESPACE rent_data
  DATAFILE 'rent_data01.dbf' SIZE 100M
  AUTOEXTEND ON NEXT 10M MAXSIZE 1G;

CREATE TABLESPACE rent_idx
  DATAFILE 'rent_idx01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

CREATE TEMPORARY TABLESPACE rent_temp
  TEMPFILE 'rent_temp01.dbf' SIZE 50M
  AUTOEXTEND ON NEXT 10M MAXSIZE 500M;

ALTER USER janviere_admin
  DEFAULT TABLESPACE rent_data
  TEMPORARY TABLESPACE rent_temp;

ALTER USER janviere_admin QUOTA UNLIMITED ON rent_data;
ALTER USER janviere_admin QUOTA UNLIMITED ON rent_idx;

EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5543);