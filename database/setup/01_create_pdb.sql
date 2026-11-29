/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental and Fleet Management
  Script:       01_create_pdb.sql
*/


ALTER SESSION SET CONTAINER = CDB$ROOT;

CREATE PLUGGABLE DATABASE d_20251sen243_janviere_rent_db
  ADMIN USER janviere_admin IDENTIFIED BY janviere
  ROLES = (DBA)
  FILE_NAME_CONVERT = ('C:\app\oradata\ORCL\pdbseed\', 'C:\app\oradata\ORCL\d_20251sen243_janviere_rent_db\');

ALTER PLUGGABLE DATABASE d_20251sen243_janviere_rent_db OPEN READ WRITE;
ALTER PLUGGABLE DATABASE d_20251sen243_janviere_rent_db SAVE STATE;

SHOW PDBS;