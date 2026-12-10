# Phase V PL/SQL Development & Design — Enterprise Vehicle Rental & Fleet Management System

- **Student Name:** Bwiza Janviere
- **Student ID:** 20251SEN243
- **Group:** D
- **Course:** INSY 8311 – Database Development with PL/SQL
- **Target PDB:** `D_20251SEN243_JANVIERE_RENT_DB`
- **Schema:** `JANVIERE_ADMIN`

---

## Compiled PL/SQL Objects & Verification Summary

All standalone PL/SQL objects (4 functions and 4 procedures) plus package `PKG_RENTAL_OPS` (specification and body) are compiled with zero errors and `VALID` status in `ALL_OBJECTS` / `USER_OBJECTS` under `JANVIERE_ADMIN` on `D_20251SEN243_JANVIERE_RENT_DB`.

### Functions (`plsql/functions/`)
- **`fn_calc_rental_days` (`01_fn_calc_rental_days.sql`):** Calculates billable rental days between pickup and return dates (minimum 1 billable day), used by booking/billing procedures and SQL queries.
- **`fn_calc_rental_total` (`02_fn_calc_rental_total.sql`):** Computes rental total charges from duration and rate, used during rental completion, billing verification, and reporting.
- **`fn_is_vehicle_available` (`03_fn_is_vehicle_available.sql`):** Evaluates vehicle status and overlapping date windows (`Y`/`N`), called by `prc_create_rental` and availability checks.
- **`fn_get_customer_balance` (`04_fn_get_customer_balance.sql`):** Computes net unpaid balance (`total_amount` on non-cancelled rentals minus `COMPLETED` payments), called by `prc_record_payment` and balance lookups.

### Procedures (`plsql/procedures/`)
- **`prc_create_rental` (`01_prc_create_rental.sql`):** Takes `IN` customer ID, vehicle ID, pickup date, expected return date, and optional pickup district (default `'Kigali'`), returning `OUT` rental ID and total amount. Validates customer and vehicle availability, looks up `DAILY_RATE` from `VEHICLE_CATEGORIES` via `CATEGORY_ID`, generates a unique `RENTAL_CODE`, inserts into `RENTALS` as `'ACTIVE'`, and updates `VEHICLES.STATUS` to `'RENTED'`.
- **`prc_record_payment` (`02_prc_record_payment.sql`):** Takes `IN` rental ID, amount paid, and payment method, returning `OUT` payment ID and remaining customer balance. Rejects cancelled rentals, generates a unique `TRANSACTION_REF`, inserts a `'COMPLETED'` row into `PAYMENTS`, and returns the updated balance via `fn_get_customer_balance`.
- **`prc_complete_rental` (`03_prc_complete_rental.sql`):** Takes `IN` rental ID and actual return date, returning `OUT` final total. Blocks already-completed or cancelled rentals, updates `ACTUAL_RETURN_DATE` and `RENTAL_STATUS` to `'COMPLETED'`, recalculates `TOTAL_AMOUNT` via `fn_calc_rental_total`, and restores `VEHICLES.STATUS` to `'AVAILABLE'`.
- **`prc_cancel_rental` (`04_prc_cancel_rental.sql`):** Takes `IN` rental ID and returns `OUT` rental status. Blocks already-cancelled or completed rentals, updates `RENTAL_STATUS` to `'CANCELLED'`, sets `TOTAL_AMOUNT` to `0`, and restores `VEHICLES.STATUS` to `'AVAILABLE'`.

### Package & Bulk Operations (`plsql/packages/01_pkg_rental_ops.sql`)
- **`pkg_rental_ops` (Spec & Body):** Groups related rental/rate operations (`fn_is_valid_days` and `prc_bulk_adjust_category_rates`), includes a private helper function (`fn_calc_new_rate`) in the package body, and uses an explicit cursor (`c_categories`) with `BULK COLLECT` and `FORALL` to update `VEHICLE_CATEGORIES.DAILY_RATE` while reporting matching `AVAILABLE` vehicles in `VEHICLES`.

### Window Analytics (`plsql/analytics/01_window_analytics.sql`)
- Ranks pickup districts by total revenue (`RANK` and `DENSE_RANK`) and computes sequential row comparisons (`LAG`) and cumulative running totals (`SUM(...) OVER (...)`) ordered by pickup date.

### End-to-End Verification Highlights
- **Booking & Payment Flow:** Created `rental_id = 2465` (`total_amount = 168`), recorded payment `payment_id = 2221` (`amount_paid = 100`, `remaining_balance = 68`), and completed `rental_id = 2465` (`final_total = 168`, returning `vehicle_id = 1` to `'AVAILABLE'`).
- **Cancellation Flow:** Created temporary `rental_id = 2466` (`total_amount = 112`) and cancelled it cleanly (`rental_status = 'CANCELLED'`, returning `vehicle_id = 1` to `'AVAILABLE'`).
- **Package, Exceptions & Rollback:** Verified `PKG_RENTAL_OPS` (`PACKAGE` and `PACKAGE BODY` `VALID`), caught custom application exceptions (`ORA-20101` for out-of-range rate percentage and `ORA-20102` for missing category ID), and verified `SAVEPOINT sp_before_rate_change` + `ROLLBACK TO sp_before_rate_change` kept `SUV` (`category_id = 1`) at `DAILY_RATE = 56`.

### Execution Screenshots (`plsql/screenshots/`)
- ![Valid Objects and Lifecycle Flow](screenshots/01_valid_objects_and_lifecycle.png)
- ![PDB Context and Valid Objects](screenshots/01_pdb_and_valid_objects.png)
- ![Window Analytics — District Ranking](screenshots/02a_window_analytics_ranking.png)
- ![Window Analytics — Running Total](screenshots/02b_window_analytics_running_total.png)
- ![Package Compilation and Bulk Execution](screenshots/03_package_cursor_bulk.png)
- ![Exception Handling and Transaction Rollback](screenshots/04_exceptions_and_rollback.png)

---

## Design Questions & Project Answers

### 1. Which business problem does each of your procedures and functions solve, and why should that logic live in the database rather than in the application?

#### Procedures (Data-Changing Operations)
- **`prc_create_rental` (`IN` customer ID, vehicle ID, pickup date, expected return date, optional pickup district; `OUT` rental ID, total amount):** Prevents double-booking and missing-rate errors by validating customer and vehicle availability, reading `DAILY_RATE` from `VEHICLE_CATEGORIES`, generating `RENTAL_CODE`, creating the `'ACTIVE'` rental, and marking the vehicle `'RENTED'` atomically.
- **`prc_record_payment` (`IN` rental ID, amount paid, payment method; `OUT` payment ID, remaining balance):** Prevents payments against cancelled rentals and missing transaction references by validating rental state, generating `TRANSACTION_REF`, recording `'COMPLETED'` payments, and returning the customer's remaining balance.
- **`prc_complete_rental` (`IN` rental ID, actual return date; `OUT` final total):** Ensures vehicle turn-ins update rental status to `'COMPLETED'`, compute final charges via `fn_calc_rental_total`, and release the vehicle back to `'AVAILABLE'` in one transaction.
- **`prc_cancel_rental` (`IN` rental ID; `OUT` rental status):** Ensures cancelled rentals are marked `'CANCELLED'` with `total_amount = 0` and release the assigned vehicle back to `'AVAILABLE'` while preventing invalid state transitions.
- **`pkg_rental_ops.prc_bulk_adjust_category_rates` (`IN` category ID, percentage increase; `OUT` rows updated, status message):** Uses an explicit cursor, `BULK COLLECT`, and `FORALL` to apply validated rate adjustments across category records in bulk while counting available vehicles in that category.

#### Functions (Calculations, Validations & Lookups)
- **`fn_calc_rental_days`:** Calculates billable rental days between pickup and return dates (minimum 1 billable day), called by booking/billing logic and SQL reports.
- **`fn_calc_rental_total`:** Computes rental total charges for a rental, called during rental completion, billing verification, and reporting queries.
- **`fn_is_vehicle_available`:** Checks whether a given vehicle is eligible/available for a requested date window (`'Y'`/`'N'`), called by `prc_create_rental` and availability checks.
- **`fn_get_customer_balance`:** Computes net unpaid balance across non-cancelled rentals minus `'COMPLETED'` payments, called by `prc_record_payment` and customer balance queries.
- **`pkg_rental_ops.fn_is_valid_days`:** Validates that start and end dates are non-null and `end_date > start_date`, returning `'Y'` or `'N'`.

#### Why This Logic Belongs in the Database
Keeping rental booking validation, total and balance calculations, status transitions, bulk updates, and vehicle availability checks inside Oracle PL/SQL enforces **centralized business rules directly next to the data**, regardless of which client or script connects. It also reduces network round-trips during multi-step data changes and ensures integrity rules cannot be bypassed by ad-hoc SQL sessions or external tools.

---

### 2. How will your code keep working if the data type or size of a column changes later?
Every PL/SQL variable, cursor record field, collection element type, and subprogram parameter that mirrors a table column uses **`%TYPE`** (or **`%ROWTYPE`**) anchored directly to the underlying table column in `JANVIERE_ADMIN`—for example, `v_rental_code rentals.rental_code%TYPE`, `vehicle_categories.category_id%TYPE`, `vehicle_categories.daily_rate%TYPE`, or `p_amount_paid payments.amount_paid%TYPE`. If a column is widened later (such as increasing `VARCHAR2` length or `NUMBER` precision), the PL/SQL object automatically inherits the updated column definition upon recompilation without manual variable edits.

---

### 3. Which values in your code might change in the future, and how will you avoid writing them directly into the code?
Business rules and operational values that can change over time include:
- Allowed rental statuses (`ACTIVE`, `COMPLETED`, `CANCELLED`), vehicle statuses (`AVAILABLE`, `RENTED`), and payment statuses/methods
- Minimum billable rental days, allowed percentage adjustment bounds, default pickup district, or rate/fee schedules
- Generated reference formats or business thresholds

Instead of scattering hardcoded strings and numbers across every procedure and function, I define named constants (`c_*`) and read reference/rate values from database tables (`VEHICLE_CATEGORIES.daily_rate`, `RENTALS.daily_rate_applied`, `PAYMENTS.amount_paid`) so policy changes only require controlled updates rather than hunting through multiple blocks of code.

---

### 4. Which Oracle errors can each subprogram raise, and how will you turn them into messages a user can understand?
Subprograms can encounter both **predefined Oracle exceptions** (`NO_DATA_FOUND` when a lookup/ID does not exist, `TOO_MANY_ROWS` when a single-row lookup is ambiguous, `ZERO_DIVIDE` in ratio/average calculations, and `VALUE_ERROR` / `INVALID_NUMBER` on bad conversions) and **constraint/custom business-rule errors** (`ORA-02290` check constraint violation, `ORA-02291` parent key not found, `ORA-02292` child record exists, `ORA-00001` unique violation via `PRAGMA EXCEPTION_INIT`, plus custom application exceptions raised with `RAISE_APPLICATION_ERROR(-20001 .. -20999, ...)`).

In every subprogram's `EXCEPTION` block, I close any open cursor if needed, roll back any partial changes to the subprogram's `SAVEPOINT` or outer rollback point, and map technical or constraint failures to clear, plain-language messages stating **what failed and why** (such as `ORA-20101` for invalid percentage input or `ORA-20102` when no matching category record exists).

---

### 5. Where should each COMMIT happen: inside the procedure or in the program that calls it? Why?
- **Standalone business procedures** (`prc_create_rental`, `prc_record_payment`, `prc_complete_rental`, and `prc_cancel_rental`) manage their own atomic unit of work using `SAVEPOINT`, `ROLLBACK TO <savepoint>` on error, and `COMMIT` only after all steps in that operation succeed.
- **Functions** (`fn_calc_rental_days`, `fn_calc_rental_total`, `fn_is_vehicle_available`, `fn_get_customer_balance`, and `pkg_rental_ops.fn_is_valid_days`) never `COMMIT` or `ROLLBACK` because functions can be invoked inside `SELECT` or DML statements where transaction control is forbidden (`ORA-14551`).
- **Bulk/caller procedures and test scripts** (such as `pkg_rental_ops.prc_bulk_adjust_category_rates` when invoked inside a transaction or `SAVEPOINT` test) can let the caller control `COMMIT` or `ROLLBACK TO <savepoint>` so callers can group multiple operations or roll back test adjustments cleanly.

---

### 6. What does each window-function result tell you about your business, and what decision could someone make from it?
- **Ranking (`RANK` / `DENSE_RANK` / `ROW_NUMBER`):** Ranks vehicles or pickup districts by revenue and rental volume (such as `Rubavu` leading total revenue at `32,412` followed by `Nyarugenge` at `32,278`), helping management spot top-performing fleet assets and high-demand districts for fleet expansion or maintenance scheduling.
- **Row-to-row comparison (`LAG` / `LEAD`):** Compares a period's or booking's revenue/amount against the previous record (`PREV_RENTAL_AMOUNT` and `DIFF_FROM_PREV_RENTAL`), highlighting sudden drops or spikes in demand across districts or dates.
- **Running totals (`SUM(...) OVER (...)`):** Tracks cumulative revenue (`RUNNING_TOTAL_REVENUE`) across ordered bookings, showing how quickly revenue targets or milestones are reached over time.

---

### 7. How will you prove that every object you created compiled without errors?
After running the PL/SQL scripts in `D_20251SEN243_JANVIERE_RENT_DB`, I query `ALL_OBJECTS` / `USER_OBJECTS` (checking `object_name`, `object_type`, and `status = 'VALID'`) and run `SHOW ERRORS` / query `ALL_ERRORS` to confirm zero compilation errors exist for every function, procedure, package, and package body, capturing the SQL*Plus output alongside `SHOW CON_NAME;`.

---

### 8. What naming convention will you use for procedures, functions, packages, cursors, exceptions, parameters and variables, and why does a convention matter?

| Element | Prefix / Convention | Example |
| :--- | :--- | :--- |
| Procedure | `prc_<action>_<entity>` | `prc_create_rental` |
| Function | `fn_<purpose>` | `fn_calc_rental_total` |
| Package (Spec & Body) | `pkg_<domain>` | `pkg_rental_ops` |
| Explicit Cursor | `cur_<description>` / `c_<description>` | `c_categories` |
| Exception | `e_<condition>` | `e_invalid_input` |
| Parameter (`IN` / `OUT` / `IN OUT`) | `p_<name>` | `p_category_id`, `p_rows_updated` |
| Local Variable | `v_<name>` | `v_new_rates`, `v_avail_cnt` |
| Constant | `c_<name>` | `c_status_active` |

A consistent naming convention makes code immediately readable, prevents accidental shadowing between local variables and table columns, clarifies parameter direction and scope at a glance, and keeps multi-file team and course submissions maintainable.