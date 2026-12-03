/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/dml/05_staging_load.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

-- Staging table for raw CSV import via SQL*Loader
CREATE TABLE stg_vehicle_rentals_raw (
    rental_id            VARCHAR2(100),
    customer_code        VARCHAR2(100),
    customer_type        VARCHAR2(100),
    vehicle_id           VARCHAR2(100),
    vehicle_model        VARCHAR2(150),
    vehicle_category     VARCHAR2(100),
    pickup_district      VARCHAR2(100),
    pickup_date          VARCHAR2(50),
    expected_return_date VARCHAR2(50),
    actual_return_date   VARCHAR2(50),
    daily_rate           VARCHAR2(50),
    total_amount         VARCHAR2(50),
    payment_method       VARCHAR2(100),
    rental_status        VARCHAR2(100),
    add_ons              VARCHAR2(4000)
) TABLESPACE rent_data;

-- Run from OS command prompt (in the directory containing vehicle_rentals_raw.csv & load_rentals.ctl):
-- sqlldr janviere_admin/<password>@D_20251SEN243_JANVIERE_RENT_DB control=load_rentals.ctl log=load_rentals.log