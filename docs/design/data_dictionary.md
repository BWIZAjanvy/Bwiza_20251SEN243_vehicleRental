# Logical Data Dictionary — Enterprise Vehicle Rental & Fleet Management

> **Note:** Physical Oracle data types, column lengths, and check constraints are intentionally omitted in Phase II and will be added during Phase IV implementation.

---

## 1. `CUSTOMER`
Stores unique, anonymised customer profiles and service tiers.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `customer_id` | PK | Surrogate unique identifier assigned to each customer record. | Yes | Yes |
| `customer_code` | — | Anonymised customer reference code sourced from raw records (e.g., `CUST-1164`). | Yes | Yes |
| `customer_type` | — | Standardized customer segment classification (`Corporate`, `Individual`, `VIP`). | Yes | No |

---

## 2. `LOCATION`
Stores canonical pickup branches and operating districts.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `location_id` | PK | Surrogate unique identifier for each rental branch/district. | Yes | Yes |
| `district_name` | — | Standardized district or city name where vehicles are picked up (e.g., `Gasabo`, `Rubavu`). | Yes | Yes |

---

## 3. `VEHICLE_CATEGORY`
Stores standardized vehicle classes for fleet categorization and pricing analysis.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `category_id` | PK | Surrogate unique identifier for each vehicle category. | Yes | Yes |
| `category_name` | — | Standardized vehicle class name (`SUV`, `Sedan`, `Van`, `Compact`, `4x4`). | Yes | Yes |

---

## 4. `VEHICLE`
Stores individual fleet vehicles, models, category assignments, and standard daily rental rates.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `vehicle_id` | PK | Natural unique fleet identifier for each vehicle (e.g., `VEH-101`). | Yes | Yes |
| `vehicle_model` | — | Manufacturer make and model name of the vehicle (e.g., `Toyota RAV4`). | Yes | No |
| `category_id` | FK | References `VEHICLE_CATEGORY(category_id)` to classify the vehicle's tier. | Yes | No |
| `daily_rate` | — | Standard daily rental fee charged for the vehicle in USD. | Yes | No |

---

## 5. `RENTAL`
Stores individual vehicle rental transactions, schedules, billing totals, and statuses.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `rental_id` | PK | Unique business transaction identifier for each rental booking (e.g., `RNT-10001`). | Yes | Yes |
| `customer_id` | FK | References `CUSTOMER(customer_id)` identifying the customer who placed the booking. | Yes | No |
| `vehicle_id` | FK | References `VEHICLE(vehicle_id)` identifying the specific fleet vehicle rented. | Yes | No |
| `location_id` | FK | References `LOCATION(location_id)` identifying the pickup branch/district. | Yes | No |
| `pickup_date` | — | Calendar date when the customer picked up the vehicle. | Yes | No |
| `expected_return_date` | — | Scheduled calendar date when the vehicle is due to be returned. | Yes | No |
| `actual_return_date` | — | Actual calendar date the vehicle was returned; left empty (`NULL`) while a rental is still active. | No | No |
| `total_amount` | — | Total rental charge calculated for the booking period in USD. | Yes | No |
| `payment_method` | — | Standardized payment channel used by the customer (`Credit Card`, `Mobile Money`, `Cash`, `Bank Transfer`). | Yes | No |
| `rental_status` | — | Standardized lifecycle state of the rental (`Active`, `Completed`, `Late Return`, `Cancelled`). | Yes | No |

---

## 6. `ADD_ON`
Master lookup table of optional equipment and extra services available for rentals.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `add_on_id` | PK | Surrogate unique identifier for each optional add-on item. | Yes | Yes |
| `add_on_name` | — | Standardized name of the optional add-on (`GPS`, `Insurance`, `Child Seat`, `Roof Rack`). | Yes | Yes |

---

## 7. `RENTAL_ADD_ON`
Junction table resolving the many-to-many relationship between rentals and optional add-ons.

| Column Name | Key | Meaning | Required | Unique |
| :--- | :--- | :--- | :--- | :--- |
| `rental_id` | PK, FK | References `RENTAL(rental_id)`; forms part of the composite primary key. | Yes | No *(Unique as pair)* |
| `add_on_id` | PK, FK | References `ADD_ON(add_on_id)`; forms part of the composite primary key. | Yes | No *(Unique as pair)* |

---

## 8. Entity Relationships & Cardinality Summary

| Parent Entity | Child Entity | Relationship | Cardinality & Optionality |
| :--- | :--- | :--- | :--- |
| `CUSTOMER` | `RENTAL` | Places | One-to-Many (`1` to `0..*`): A customer may have zero or many rentals; each rental belongs to exactly one customer. |
| `LOCATION` | `RENTAL` | Hosts pickup for | One-to-Many (`1` to `0..*`): A location may host zero or many rentals; each rental originates at exactly one location. |
| `VEHICLE_CATEGORY` | `VEHICLE` | Classifies | One-to-Many (`1` to `0..*`): A category classifies zero or many vehicles; each vehicle belongs to exactly one category. |
| `VEHICLE` | `RENTAL` | Is assigned to | One-to-Many (`1` to `0..*`): A vehicle may be booked in zero or many rentals over time; each rental uses one vehicle. |
| `RENTAL` | `RENTAL_ADD_ON` | Includes | One-to-Many (`1` to `0..*`): A rental may include zero or many add-on items; each bridge row links to one rental. |
| `ADD_ON` | `RENTAL_ADD_ON` | Is attached to | One-to-Many (`1` to `0..*`): An add-on may appear on zero or many rentals; each bridge row links to one add-on. |
