/*
 * Student Name : Bwiza Janviere
 * Student ID   : 20251SEN243
 * Group        : D
 * Project Name : Enterprise Vehicle Rental and Fleet Management System
 * Script       : database/ddl/03_indexes.sql
 * Target PDB   : D_20251SEN243_JANVIERE_RENT_DB (Tablespace: RENT_IDX)
 */

-- ============================================================================
-- 1. FOREIGN KEY INDEXES (Prevents lock contention & speeds up joins/deletes)
-- ============================================================================
CREATE INDEX idx_vehicles_category_id
    ON vehicles (category_id)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_rentals_customer_id
    ON rentals (customer_id)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_rentals_vehicle_id
    ON rentals (vehicle_id)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_payments_rental_id
    ON payments (rental_id)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_rental_addons_addon_id
    ON rental_addons (addon_id)
    TABLESPACE RENT_IDX;

-- ============================================================================
-- 2. OPERATIONAL & REPORTING INDEXES
-- ============================================================================
CREATE INDEX idx_vehicles_status
    ON vehicles (status)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_customers_type_status
    ON customers (customer_type, customer_status)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_rentals_pickup_district
    ON rentals (pickup_district)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_rentals_status_dates
    ON rentals (rental_status, pickup_date, expected_return_date)
    TABLESPACE RENT_IDX;

CREATE INDEX idx_payments_method_date
    ON payments (payment_method, payment_date)
    TABLESPACE RENT_IDX;