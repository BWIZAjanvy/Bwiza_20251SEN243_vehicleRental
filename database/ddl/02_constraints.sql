/*
 * Student Name : Bwiza Janviere
 * Student ID   : 20251SEN243
 * Group        : D
 * Project Name : Enterprise Vehicle Rental and Fleet Management System
 * Script       : database/ddl/02_constraints.sql
 * Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
 */

-- ============================================================================
-- 1. PRIMARY KEYS
-- ============================================================================
ALTER TABLE vehicle_categories
    ADD CONSTRAINT pk_vehicle_categories PRIMARY KEY (category_id);

ALTER TABLE vehicles
    ADD CONSTRAINT pk_vehicles PRIMARY KEY (vehicle_id);

ALTER TABLE customers
    ADD CONSTRAINT pk_customers PRIMARY KEY (customer_id);

ALTER TABLE rentals
    ADD CONSTRAINT pk_rentals PRIMARY KEY (rental_id);

ALTER TABLE payments
    ADD CONSTRAINT pk_payments PRIMARY KEY (payment_id);

ALTER TABLE addons
    ADD CONSTRAINT pk_addons PRIMARY KEY (addon_id);

ALTER TABLE rental_addons
    ADD CONSTRAINT pk_rental_addons PRIMARY KEY (rental_id, addon_id);

-- ============================================================================
-- 2. UNIQUE CONSTRAINTS
-- ============================================================================
ALTER TABLE vehicle_categories
    ADD CONSTRAINT uq_vehicle_categories_name UNIQUE (category_name);

ALTER TABLE vehicles
    ADD CONSTRAINT uq_vehicles_source_code UNIQUE (source_code);

ALTER TABLE vehicles
    ADD CONSTRAINT uq_vehicles_plate UNIQUE (plate_number);

ALTER TABLE vehicles
    ADD CONSTRAINT uq_vehicles_vin UNIQUE (vin);

ALTER TABLE customers
    ADD CONSTRAINT uq_customers_code UNIQUE (customer_code);

ALTER TABLE customers
    ADD CONSTRAINT uq_customers_email UNIQUE (email);

ALTER TABLE customers
    ADD CONSTRAINT uq_customers_phone UNIQUE (phone);

ALTER TABLE customers
    ADD CONSTRAINT uq_customers_license UNIQUE (driver_license_no);

ALTER TABLE rentals
    ADD CONSTRAINT uq_rentals_code UNIQUE (rental_code);

ALTER TABLE payments
    ADD CONSTRAINT uq_payments_tx_ref UNIQUE (transaction_ref);

ALTER TABLE addons
    ADD CONSTRAINT uq_addons_name UNIQUE (addon_name);

-- ============================================================================
-- 3. CHECK CONSTRAINTS
-- ============================================================================
ALTER TABLE vehicle_categories
    ADD CONSTRAINT ck_vehicle_categories_rate
    CHECK (daily_rate > 0);

ALTER TABLE vehicle_categories
    ADD CONSTRAINT ck_vehicle_categories_deposit
    CHECK (deposit_amount >= 0);

ALTER TABLE vehicles
    ADD CONSTRAINT ck_vehicles_year
    CHECK (model_year >= 2000);

ALTER TABLE vehicles
    ADD CONSTRAINT ck_vehicles_mileage
    CHECK (mileage_km >= 0);

ALTER TABLE vehicles
    ADD CONSTRAINT ck_vehicles_status
    CHECK (status IN ('AVAILABLE', 'RENTED', 'MAINTENANCE', 'RETIRED'));

ALTER TABLE customers
    ADD CONSTRAINT ck_customers_type
    CHECK (customer_type IN ('Corporate', 'Individual', 'VIP'));

ALTER TABLE customers
    ADD CONSTRAINT ck_customers_status
    CHECK (customer_status IN ('ACTIVE', 'SUSPENDED', 'INACTIVE'));

ALTER TABLE rentals
    ADD CONSTRAINT ck_rentals_expected_return
    CHECK (expected_return_date > pickup_date);

ALTER TABLE rentals
    ADD CONSTRAINT ck_rentals_actual_return
    CHECK (actual_return_date IS NULL OR actual_return_date >= pickup_date);

ALTER TABLE rentals
    ADD CONSTRAINT ck_rentals_daily_rate
    CHECK (daily_rate_applied > 0);

ALTER TABLE rentals
    ADD CONSTRAINT ck_rentals_total_amount
    CHECK (total_amount >= 0);

ALTER TABLE rentals
    ADD CONSTRAINT ck_rentals_status
    CHECK (rental_status IN ('BOOKED', 'ACTIVE', 'COMPLETED', 'LATE_RETURN', 'CANCELLED'));

ALTER TABLE payments
    ADD CONSTRAINT ck_payments_amount
    CHECK (amount_paid > 0);

ALTER TABLE payments
    ADD CONSTRAINT ck_payments_method
    CHECK (payment_method IN ('CARD', 'MOBILE_MONEY', 'CASH', 'BANK_TRANSFER'));

ALTER TABLE payments
    ADD CONSTRAINT ck_payments_status
    CHECK (payment_status IN ('PENDING', 'COMPLETED', 'REFUNDED'));

ALTER TABLE addons
    ADD CONSTRAINT ck_addons_daily_fee
    CHECK (daily_fee >= 0);

ALTER TABLE addons
    ADD CONSTRAINT ck_addons_is_active
    CHECK (is_active IN ('Y', 'N'));

ALTER TABLE rental_addons
    ADD CONSTRAINT ck_rental_addons_qty
    CHECK (quantity >= 1);

ALTER TABLE rental_addons
    ADD CONSTRAINT ck_rental_addons_subtotal
    CHECK (addon_subtotal >= 0);

-- ============================================================================
-- 4. FOREIGN KEYS (Delete Actions per Data Dictionary)
-- ============================================================================
-- ON DELETE SET NULL: Keep vehicle records if a category tier is removed
ALTER TABLE vehicles
    ADD CONSTRAINT fk_vehicles_category
    FOREIGN KEY (category_id)
    REFERENCES vehicle_categories (category_id)
    ON DELETE SET NULL;

-- NO ACTION (Oracle default): Protect customer & vehicle rental history
ALTER TABLE rentals
    ADD CONSTRAINT fk_rentals_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers (customer_id);

ALTER TABLE rentals
    ADD CONSTRAINT fk_rentals_vehicle
    FOREIGN KEY (vehicle_id)
    REFERENCES vehicles (vehicle_id);

-- NO ACTION (Oracle default): Protect financial audit trail
ALTER TABLE payments
    ADD CONSTRAINT fk_payments_rental
    FOREIGN KEY (rental_id)
    REFERENCES rentals (rental_id);

-- ON DELETE CASCADE: Remove dependent rental add-on lines when a rental is deleted
ALTER TABLE rental_addons
    ADD CONSTRAINT fk_rental_addons_rental
    FOREIGN KEY (rental_id)
    REFERENCES rentals (rental_id)
    ON DELETE CASCADE;

-- NO ACTION (Oracle default): Prevent deleting an add-on referenced by rentals
ALTER TABLE rental_addons
    ADD CONSTRAINT fk_rental_addons_addon
    FOREIGN KEY (addon_id)
    REFERENCES addons (addon_id);