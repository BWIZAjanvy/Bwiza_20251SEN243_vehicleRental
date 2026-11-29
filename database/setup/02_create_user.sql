/*
  Name:         Bwiza Janviere
  Student ID:   20251SEN243
  Group:        D
  Project Name: Enterprise Vehicle Rental and Fleet Management
  Script:       02_create_user.sql
*/

ALTER SESSION SET CONTAINER = d_20251sen243_janviere_rent_db;
ALTER USER janviere_admin IDENTIFIED BY janviere ACCOUNT UNLOCK;
GRANT CREATE SESSION, DBA TO janviere_admin;

CONNECT janviere_admin/janviere@//localhost:1521/d_20251sen243_janviere_rent_db
SHOW USER;
SHOW CON_NAME;