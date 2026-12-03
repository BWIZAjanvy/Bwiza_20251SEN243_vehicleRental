/*
- Student Name : Bwiza Janviere
- Student ID   : 20251SEN243
- Group        : D
- Project Name : Enterprise Vehicle Rental and Fleet Management System
- Script       : database/dml/07_load_tables.sql
- Target PDB   : D_20251SEN243_JANVIERE_RENT_DB
*/

-- 1. VEHICLE_CATEGORIES
INSERT INTO vehicle_categories (category_name, daily_rate, deposit_amount, description)
SELECT
    TRIM(vehicle_category) AS category_name,
    MAX(
        TO_NUMBER(
            REGEXP_REPLACE(TRIM(daily_rate), '[^0-9.]', '')
            DEFAULT NULL ON CONVERSION ERROR
        )
    ) AS daily_rate,
    ROUND(
        MAX(
            TO_NUMBER(
                REGEXP_REPLACE(TRIM(daily_rate), '[^0-9.]', '')
                DEFAULT NULL ON CONVERSION ERROR
            )
        ) * 2,
        2
    ) AS deposit_amount,
    'Category imported from vehicle_rentals_raw.csv'
FROM stg_vehicle_rentals_raw s
WHERE TRIM(vehicle_category) IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM vehicle_categories vc_existing
      WHERE UPPER(vc_existing.category_name) = UPPER(TRIM(s.vehicle_category))
  )
GROUP BY TRIM(vehicle_category)
HAVING MAX(
    TO_NUMBER(
        REGEXP_REPLACE(TRIM(daily_rate), '[^0-9.]', '')
        DEFAULT NULL ON CONVERSION ERROR
    )
) > 0;

-- 2. VEHICLES
INSERT INTO vehicles (
    category_id,
    source_code,
    plate_number,
    vin,
    make,
    model,
    model_year,
    mileage_km,
    status
)
SELECT
    vc.category_id,
    s.vehicle_id AS source_code,
    'RAA' || LPAD(ROW_NUMBER() OVER (ORDER BY s.vehicle_id), 3, '0') || 'A' AS plate_number,
    RPAD(REPLACE(s.vehicle_id, '-', '') || 'VIN2026', 17, '0') AS vin,
    REGEXP_SUBSTR(TRIM(s.vehicle_model), '^\S+') AS make,
    NVL(
        REGEXP_SUBSTR(TRIM(s.vehicle_model), '\s+(.+)$', 1, 1, NULL, 1),
        TRIM(s.vehicle_model)
    ) AS model,
    2024 AS model_year,
    15000 AS mileage_km,
    'AVAILABLE' AS status
FROM (
    SELECT
        TRIM(vehicle_id) AS vehicle_id,
        MIN(TRIM(vehicle_model)) AS vehicle_model,
        MIN(TRIM(vehicle_category)) AS vehicle_category
    FROM stg_vehicle_rentals_raw
    WHERE TRIM(vehicle_id) IS NOT NULL
    GROUP BY TRIM(vehicle_id)
) s
LEFT JOIN vehicle_categories vc
    ON UPPER(TRIM(s.vehicle_category)) = UPPER(vc.category_name)
WHERE NOT EXISTS (
    SELECT 1
    FROM vehicles v_existing
    WHERE v_existing.source_code = s.vehicle_id
);

-- Backfill category_id on VEHICLES if categories were populated after vehicles
UPDATE vehicles v
SET v.category_id = (
    SELECT vc.category_id
    FROM stg_vehicle_rentals_raw s
    JOIN vehicle_categories vc
        ON UPPER(TRIM(s.vehicle_category)) = UPPER(vc.category_name)
    WHERE TRIM(s.vehicle_id) = v.source_code
      AND ROWNUM = 1
)
WHERE v.category_id IS NULL;

-- 3. CUSTOMERS
INSERT INTO customers (
    customer_code,
    full_name,
    customer_type,
    email,
    phone,
    driver_license_no,
    license_expiry_date,
    customer_status,
    created_at
)
SELECT
    s.customer_code,
    'Customer ' || s.customer_code AS full_name,
    CASE UPPER(TRIM(s.customer_type))
        WHEN 'CORPORATE'  THEN 'Corporate'
        WHEN 'INDIVIDUAL' THEN 'Individual'
        WHEN 'VIP'        THEN 'VIP'
        ELSE 'Individual'
    END AS customer_type,
    LOWER(REPLACE(s.customer_code, '-', '')) || '@rentfleet.rw' AS email,
    '+25078' || LPAD(ROW_NUMBER() OVER (ORDER BY s.customer_code), 7, '0') AS phone,
    'DL-' || REPLACE(s.customer_code, '-', '') AS driver_license_no,
    DATE '2028-12-31' AS license_expiry_date,
    'ACTIVE' AS customer_status,
    SYSDATE AS created_at
FROM (
    SELECT
        TRIM(customer_code) AS customer_code,
        MIN(TRIM(customer_type)) AS customer_type
    FROM stg_vehicle_rentals_raw
    WHERE TRIM(customer_code) IS NOT NULL
    GROUP BY TRIM(customer_code)
) s
WHERE NOT EXISTS (
    SELECT 1
    FROM customers c_existing
    WHERE c_existing.customer_code = s.customer_code
);

-- 4. ADDONS
INSERT INTO addons (addon_name, daily_fee, is_active)
SELECT
    DISTINCT TRIM(token) AS addon_name,
    15 AS daily_fee,
    'Y' AS is_active
FROM (
    SELECT TRIM(REGEXP_SUBSTR(s.add_ons, '[^,]+', 1, LEVEL)) AS token
    FROM (
        SELECT DISTINCT TRIM(add_ons) AS add_ons
        FROM stg_vehicle_rentals_raw
        WHERE add_ons IS NOT NULL
          AND TRIM(add_ons) IS NOT NULL
          AND UPPER(TRIM(add_ons)) <> 'NONE'
    ) s
    CONNECT BY LEVEL <= REGEXP_COUNT(s.add_ons, ',') + 1
       AND PRIOR s.add_ons = s.add_ons
       AND PRIOR SYS_GUID() IS NOT NULL
)
WHERE token IS NOT NULL
  AND UPPER(token) <> 'NONE'
  AND NOT EXISTS (
      SELECT 1
      FROM addons a_existing
      WHERE UPPER(a_existing.addon_name) = UPPER(TRIM(token))
  );

-- 5. RENTALS (deduplicated by rental_code with multi-format date & numeric parsing)
INSERT INTO rentals (
    rental_code,
    customer_id,
    vehicle_id,
    pickup_district,
    pickup_date,
    expected_return_date,
    actual_return_date,
    daily_rate_applied,
    total_amount,
    rental_status
)
WITH parsed_dates AS (
    SELECT
        TRIM(s.rental_id) AS rental_code,
        c.customer_id,
        v.vehicle_id,
        INITCAP(TRIM(s.pickup_district)) AS pickup_district,
        COALESCE(
            TO_DATE(TRIM(s.pickup_date) DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
            TO_DATE(TRIM(s.pickup_date) DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
            TO_DATE(TRIM(s.pickup_date) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY')
        ) AS p_date,
        COALESCE(
            TO_DATE(TRIM(s.expected_return_date) DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
            TO_DATE(TRIM(s.expected_return_date) DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
            TO_DATE(TRIM(s.expected_return_date) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY')
        ) AS exp_date,
        COALESCE(
            TO_DATE(TRIM(s.actual_return_date) DEFAULT NULL ON CONVERSION ERROR, 'YYYY-MM-DD'),
            TO_DATE(TRIM(s.actual_return_date) DEFAULT NULL ON CONVERSION ERROR, 'MM/DD/YYYY'),
            TO_DATE(TRIM(s.actual_return_date) DEFAULT NULL ON CONVERSION ERROR, 'DD/MM/YYYY')
        ) AS act_date,
        COALESCE(
            TO_NUMBER(REGEXP_REPLACE(TRIM(s.daily_rate), '[^0-9.]', '') DEFAULT NULL ON CONVERSION ERROR),
            50
        ) AS daily_rate_applied,
        GREATEST(
            0,
            NVL(
                TO_NUMBER(REGEXP_REPLACE(TRIM(s.total_amount), '[^0-9.]', '') DEFAULT NULL ON CONVERSION ERROR),
                0
            )
        ) AS total_amount,
        CASE UPPER(TRIM(s.rental_status))
            WHEN 'BOOKED'      THEN 'BOOKED'
            WHEN 'ACTIVE'      THEN 'ACTIVE'
            WHEN 'COMPLETED'   THEN 'COMPLETED'
            WHEN 'LATE RETURN' THEN 'LATE_RETURN'
            WHEN 'LATE_RETURN' THEN 'LATE_RETURN'
            WHEN 'CANCELLED'   THEN 'CANCELLED'
            ELSE 'COMPLETED'
        END AS rental_status,
        ROW_NUMBER() OVER (PARTITION BY TRIM(s.rental_id) ORDER BY s.ROWID) AS rn
    FROM stg_vehicle_rentals_raw s
    JOIN customers c
        ON TRIM(s.customer_code) = c.customer_code
    JOIN vehicles v
        ON TRIM(s.vehicle_id) = v.source_code
    WHERE TRIM(s.rental_id) IS NOT NULL
      AND NVL(
            TO_NUMBER(REGEXP_REPLACE(TRIM(s.total_amount), '[^0-9.]', '') DEFAULT NULL ON CONVERSION ERROR),
            0
          ) > 0
      AND NOT EXISTS (
          SELECT 1
          FROM rentals r_existing
          WHERE r_existing.rental_code = TRIM(s.rental_id)
      )
)
SELECT
    rental_code,
    customer_id,
    vehicle_id,
    pickup_district,
    NVL(p_date, DATE '2026-01-01') AS pickup_date,
    CASE
        WHEN NVL(exp_date, NVL(p_date, DATE '2026-01-01') + 1) <= NVL(p_date, DATE '2026-01-01')
            THEN NVL(p_date, DATE '2026-01-01') + 1
        ELSE NVL(exp_date, NVL(p_date, DATE '2026-01-01') + 1)
    END AS expected_return_date,
    CASE
        WHEN act_date IS NULL THEN NULL
        WHEN act_date < NVL(p_date, DATE '2026-01-01') THEN NVL(p_date, DATE '2026-01-01')
        ELSE act_date
    END AS actual_return_date,
    daily_rate_applied,
    total_amount,
    rental_status
FROM parsed_dates
WHERE rn = 1;

-- 6. PAYMENTS (one payment record per rental)
INSERT INTO payments (
    rental_id,
    payment_date,
    amount_paid,
    payment_method,
    payment_status,
    transaction_ref
)
SELECT
    r.rental_id,
    NVL(r.actual_return_date, r.pickup_date) AS payment_date,
    MAX(TO_NUMBER(REGEXP_REPLACE(TRIM(s.total_amount), '[^0-9.]', '') DEFAULT NULL ON CONVERSION ERROR)) AS amount_paid,
    MAX(
        CASE UPPER(REGEXP_REPLACE(TRIM(s.payment_method), '\s+', ' '))
            WHEN 'CREDIT CARD'   THEN 'CARD'
            WHEN 'CARD'          THEN 'CARD'
            WHEN 'MOBILE MONEY'  THEN 'MOBILE_MONEY'
            WHEN 'MOBILE_MONEY'  THEN 'MOBILE_MONEY'
            WHEN 'CASH'          THEN 'CASH'
            WHEN 'BANK TRANSFER' THEN 'BANK_TRANSFER'
            WHEN 'BANK_TRANSFER' THEN 'BANK_TRANSFER'
            ELSE 'CASH'
        END
    ) AS payment_method,
    'COMPLETED' AS payment_status,
    'TX-' || r.rental_code AS transaction_ref
FROM stg_vehicle_rentals_raw s
JOIN rentals r
    ON TRIM(s.rental_id) = r.rental_code
WHERE NVL(
        TO_NUMBER(REGEXP_REPLACE(TRIM(s.total_amount), '[^0-9.]', '') DEFAULT NULL ON CONVERSION ERROR),
        0
      ) > 0
  AND NOT EXISTS (
      SELECT 1
      FROM payments p_existing
      WHERE p_existing.rental_id = r.rental_id
  )
GROUP BY r.rental_id, r.rental_code, r.actual_return_date, r.pickup_date;

-- 7. RENTAL_ADDONS
INSERT INTO rental_addons (rental_id, addon_id, quantity, addon_subtotal)
SELECT
    r.rental_id,
    a.addon_id,
    COUNT(*) AS quantity,
    COUNT(*) * a.daily_fee AS addon_subtotal
FROM (
    SELECT
        TRIM(s.rental_id) AS rental_code,
        TRIM(REGEXP_SUBSTR(TRIM(s.add_ons), '[^,]+', 1, LEVEL)) AS addon_token
    FROM stg_vehicle_rentals_raw s
    WHERE s.add_ons IS NOT NULL
      AND TRIM(s.add_ons) IS NOT NULL
      AND UPPER(TRIM(s.add_ons)) <> 'NONE'
    CONNECT BY LEVEL <= REGEXP_COUNT(TRIM(s.add_ons), ',') + 1
       AND PRIOR s.rental_id = s.rental_id
       AND PRIOR SYS_GUID() IS NOT NULL
) parsed
JOIN rentals r
    ON parsed.rental_code = r.rental_code
JOIN addons a
    ON UPPER(parsed.addon_token) = UPPER(a.addon_name)
WHERE parsed.addon_token IS NOT NULL
  AND UPPER(parsed.addon_token) <> 'NONE'
  AND NOT EXISTS (
      SELECT 1
      FROM rental_addons ra_existing
      WHERE ra_existing.rental_id = r.rental_id
        AND ra_existing.addon_id = a.addon_id
  )
GROUP BY r.rental_id, a.addon_id, a.daily_fee;

COMMIT;