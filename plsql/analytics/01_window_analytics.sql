-- ============================================================================
-- Name         : Bwiza Janviere
-- Student ID   : 20251SEN243
-- Group        : Group D
-- Project Name : Enterprise Vehicle Rental and Fleet Management System
-- File         : plsql/analytics/01_window_analytics.sql
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Business Question 1:
-- Which pickup districts generate the highest rental revenue, and how do they
-- rank relative to one another across non-cancelled rentals?
-- ----------------------------------------------------------------------------
SELECT
    NVL(pickup_district, 'Unspecified') AS pickup_district,
    COUNT(*) AS rental_count,
    NVL(SUM(total_amount), 0) AS total_revenue,
    RANK() OVER (ORDER BY NVL(SUM(total_amount), 0) DESC) AS revenue_rank,
    DENSE_RANK() OVER (ORDER BY NVL(SUM(total_amount), 0) DESC) AS dense_revenue_rank
  FROM rentals
 WHERE NVL(UPPER(rental_status), 'ACTIVE') <> 'CANCELLED'
 GROUP BY NVL(pickup_district, 'Unspecified')
 ORDER BY total_revenue DESC, pickup_district;

-- ----------------------------------------------------------------------------
-- Business Question 2:
-- How does cumulative rental revenue build over time across non-cancelled
-- rentals, and how does each rental's total compare to the previous rental?
-- ----------------------------------------------------------------------------
SELECT
    rental_id,
    rental_code,
    NVL(pickup_district, 'Unspecified') AS pickup_district,
    pickup_date,
    NVL(total_amount, 0) AS total_amount,
    LAG(NVL(total_amount, 0)) OVER (
        ORDER BY pickup_date, rental_id
    ) AS prev_rental_amount,
    NVL(total_amount, 0) - NVL(LAG(NVL(total_amount, 0)) OVER (
        ORDER BY pickup_date, rental_id
    ), 0) AS diff_from_prev_rental,
    SUM(NVL(total_amount, 0)) OVER (
        ORDER BY pickup_date, rental_id
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_total_revenue
  FROM rentals
 WHERE NVL(UPPER(rental_status), 'ACTIVE') <> 'CANCELLED'
 ORDER BY pickup_date, rental_id;

-- ----------------------------------------------------------------------------
-- Business Question 3:
-- Within each vehicle category, which vehicles bring in the most revenue and
-- how does each vehicle's revenue compare to its category average?
-- ----------------------------------------------------------------------------
SELECT
    vc.category_id,
    vc.category_name,
    v.vehicle_id,
    v.plate_number,
    v.make || ' ' || v.model AS vehicle_name,
    NVL(SUM(r.total_amount), 0) AS vehicle_revenue,
    ROUND(AVG(NVL(SUM(r.total_amount), 0)) OVER (
        PARTITION BY vc.category_id
    ), 2) AS category_avg_revenue,
    ROW_NUMBER() OVER (
        PARTITION BY vc.category_id
        ORDER BY NVL(SUM(r.total_amount), 0) DESC, v.vehicle_id
    ) AS rank_in_category
  FROM vehicle_categories vc
  JOIN vehicles v
    ON v.category_id = vc.category_id
  LEFT JOIN rentals r
    ON r.vehicle_id = v.vehicle_id
   AND NVL(UPPER(r.rental_status), 'ACTIVE') <> 'CANCELLED'
 GROUP BY
    vc.category_id,
    vc.category_name,
    v.vehicle_id,
    v.plate_number,
    v.make,
    v.model
 ORDER BY
    vc.category_id,
    rank_in_category;