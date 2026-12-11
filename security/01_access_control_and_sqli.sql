/*******************************************************************************
 * File:        01_access_control_and_sqli.sql
 * Project:     Phase VI - Security Enforcement, Audit Logging & Access Control
 * Author:      Bwiza Janviere (20251SEN243)
 * Schema:      JANVIERE_ADMIN
 * Target PDB:  D_20251SEN243_JANVIERE_RENT_DB
 * Date:        2026-12-11
 * Purpose:     Creates restricted RENTAL_CLERK user (CREATE SESSION only) and
 *              parameterized PRC_FIND_VEHICLE_BY_PLATE using bind variables
 *              to prevent SQL injection.
 *******************************************************************************/

SET DEFINE OFF
SET SERVEROUTPUT ON

-- 1. Least-Privilege User Setup
CREATE USER rental_clerk IDENTIFIED BY "ClerkPass#2026";
GRANT CREATE SESSION TO rental_clerk;

-- 2. Parameterized Lookup Procedure (Bind Variable Defense)
ALTER SESSION SET CURRENT_SCHEMA = janviere_admin;

CREATE OR REPLACE PROCEDURE prc_find_vehicle_by_plate (
    p_plate_number IN  vehicles.plate_number%TYPE,
    p_make         OUT vehicles.make%TYPE,
    p_model        OUT vehicles.model%TYPE,
    p_status       OUT vehicles.status%TYPE
) IS
BEGIN
    EXECUTE IMMEDIATE
        'SELECT make, model, status FROM vehicles WHERE plate_number = :1'
       INTO p_make, p_model, p_status
      USING p_plate_number;
END prc_find_vehicle_by_plate;
/
SHOW ERRORS