# Normalization & Field Mapping — Enterprise Vehicle Rental & Fleet Management

## 1. Identified Entities (3NF Target Schema)
Decomposing the flat raw dataset (`data/raw/vehicle_rentals_raw.csv`) produces **6 related tables** in Third Normal Form (3NF):

1. **CUSTOMER** — Stores unique, anonymised customer records and customer tiers.
2. **LOCATION** — Stores standardized branch/pickup districts.
3. **VEHICLE_CATEGORY** — Stores vehicle classifications and standard daily rental rates.
4. **VEHICLE** — Stores individual fleet vehicles, models, and category assignments.
5. **RENTAL** — Stores core rental booking/transaction records, dates, amounts, payment methods, and statuses.
6. **ADD_ON** & **RENTAL_ADD_ON** — Separates optional equipment/services (`ADD_ON`) and resolves the many-to-many relationship between rentals and add-ons via a junction table (`RENTAL_ADD_ON`).

---

## 2. Normalization (`UNF → 1NF → 2NF → 3NF`)

### Unnormalized Form (UNF)
The raw CSV table stores all customer, vehicle, location, rental, and add-on attributes in a single flat structure, with `add_ons` containing multi-valued comma-separated lists (such as `GPS, Insurance` in `RNT-10003`) and repeated entity attributes across rows.

**Sample Real Rows (UNF):**

| rental_id | customer_code | customer_type | vehicle_id | vehicle_model | vehicle_category | pickup_district | pickup_date | expected_return_date | actual_return_date | daily_rate | total_amount | payment_method | rental_status | add_ons |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| RNT-10001 | CUST-1164 | Corporate | VEH-101 | Toyota RAV4 | SUV | Rubavu | 2026-05-30 | 2026-06-03 | 2026-06-03 | 55 | 220 | Credit Card | Completed | *(blank)* |
| RNT-10002 | CUST-1140 | Corporate | VEH-110 | Ford Transit | Van | Nyarugenge | 2026-01-26 | 2026-01-27 | 2026-01-27 | 90 | 90 | Credit Card | Active | Roof Rack |
| RNT-10003 | CUST-1155 | Corporate | VEH-109 | Honda CR-V | SUV | Gasabo | 2026-10-16 | 2026-10-23 | 2026-10-23 | 56 | 392 | Cash | completed | GPS, Insurance |
| RNT-10004 | CUST-1002 | Individual | VEH-112 | Toyota Land Cruiser Prado | 4x4 | Nyarugenge | 2026-07-03 | 2026-07-08 | 2026-07-08 | 110 | 550 | Credit Card | Late Return | GPS |

---

### First Normal Form (1NF)
* **Dependency Removed:** Removed the repeating group in `add_ons` (`GPS, Insurance`) so every column holds a single atomic value and each row is uniquely identified by the composite key `(rental_id, add_on_name)`.

**Sample Real Rows (1NF):**

| rental_id (PK) | add_on_name (PK) | customer_code | customer_type | vehicle_id | vehicle_model | vehicle_category | pickup_district | pickup_date | expected_return_date | actual_return_date | daily_rate | total_amount | payment_method | rental_status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| RNT-10001 | NONE | CUST-1164 | Corporate | VEH-101 | Toyota RAV4 | SUV | Rubavu | 2026-05-30 | 2026-06-03 | 2026-06-03 | 55 | 220 | Credit Card | Completed |
| RNT-10002 | Roof Rack | CUST-1140 | Corporate | VEH-110 | Ford Transit | Van | Nyarugenge | 2026-01-26 | 2026-01-27 | 2026-01-27 | 90 | 90 | Credit Card | Active |
| RNT-10003 | GPS | CUST-1155 | Corporate | VEH-109 | Honda CR-V | SUV | Gasabo | 2026-10-16 | 2026-10-23 | 2026-10-23 | 56 | 392 | Cash | completed |
| RNT-10003 | Insurance | CUST-1155 | Corporate | VEH-109 | Honda CR-V | SUV | Gasabo | 2026-10-16 | 2026-10-23 | 2026-10-23 | 56 | 392 | Cash | completed |
| RNT-10004 | GPS | CUST-1002 | Individual | VEH-112 | Toyota Land Cruiser Prado | 4x4 | Nyarugenge | 2026-07-03 | 2026-07-08 | 2026-07-08 | 110 | 550 | Credit Card | Late Return |

---

### Second Normal Form (2NF)
* **Dependency Removed:** Removed partial dependencies where customer, vehicle, location, dates, and payment attributes depended only on `rental_id` rather than the full composite key `(rental_id, add_on_id)`.

#### Table 2A: `RENTAL_2NF`
| rental_id (PK) | customer_code | customer_type | vehicle_id | vehicle_model | vehicle_category | pickup_district | pickup_date | expected_return_date | actual_return_date | daily_rate | total_amount | payment_method | rental_status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| RNT-10001 | CUST-1164 | Corporate | VEH-101 | Toyota RAV4 | SUV | Rubavu | 2026-05-30 | 2026-06-03 | 2026-06-03 | 55 | 220 | Credit Card | Completed |
| RNT-10002 | CUST-1140 | Corporate | VEH-110 | Ford Transit | Van | Nyarugenge | 2026-01-26 | 2026-01-27 | 2026-01-27 | 90 | 90 | Credit Card | Active |
| RNT-10003 | CUST-1155 | Corporate | VEH-109 | Honda CR-V | SUV | Gasabo | 2026-10-16 | 2026-10-23 | 2026-10-23 | 56 | 392 | Cash | completed |
| RNT-10004 | CUST-1002 | Individual | VEH-112 | Toyota Land Cruiser Prado | 4x4 | Nyarugenge | 2026-07-03 | 2026-07-08 | 2026-07-08 | 110 | 550 | Credit Card | Late Return |

#### Table 2B: `RENTAL_ADD_ON_2NF`
| rental_id (PK, FK) | add_on_name (PK) |
| :--- | :--- |
| RNT-10002 | Roof Rack |
| RNT-10003 | GPS |
| RNT-10003 | Insurance |
| RNT-10004 | GPS |

*(Note: `RNT-10001` has no optional add-ons, so it has zero rows in the add-on bridge table.)*

---

### Third Normal Form (3NF)
* **Dependency Removed (Customer Split):** Removed the transitive dependency where `customer_type` depended on `customer_code` rather than `rental_id`.
* **Dependency Removed (Vehicle & Category Split):** Removed transitive dependencies where `vehicle_model` and `vehicle_category` depended on `vehicle_id`, and `daily_rate` depended on the vehicle/category rather than `rental_id`.
* **Dependency Removed (Location & Add-On Lookup Split):** Removed transitive dependencies on location naming (`pickup_district` → `LOCATION`) and add-on master names (`add_on_name` → `ADD_ON`) so descriptive attributes live in dedicated lookup tables.

#### Table 3A: `CUSTOMER`
| customer_id (PK) | customer_code | customer_type |
| :--- | :--- | :--- |
| 1 | CUST-1164 | Corporate |
| 2 | CUST-1140 | Corporate |
| 3 | CUST-1155 | Corporate |
| 4 | CUST-1002 | Individual |

#### Table 3B: `LOCATION`
| location_id (PK) | district_name |
| :--- | :--- |
| 1 | Rubavu |
| 2 | Nyarugenge |
| 3 | Gasabo |

#### Table 3C: `VEHICLE_CATEGORY`
| category_id (PK) | category_name |
| :--- | :--- |
| 1 | SUV |
| 2 | Van |
| 3 | 4x4 |

#### Table 3D: `VEHICLE`
| vehicle_id (PK) | vehicle_model | category_id (FK) | daily_rate |
| :--- | :--- | :--- | :--- |
| VEH-101 | Toyota RAV4 | 1 | 55 |
| VEH-110 | Ford Transit | 2 | 90 |
| VEH-109 | Honda CR-V | 1 | 56 |
| VEH-112 | Toyota Land Cruiser Prado | 3 | 110 |

#### Table 3E: `RENTAL`
| rental_id (PK) | customer_id (FK) | vehicle_id (FK) | location_id (FK) | pickup_date | expected_return_date | actual_return_date | total_amount | payment_method | rental_status |
| :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- | :--- |
| RNT-10001 | 1 | VEH-101 | 1 | 2026-05-30 | 2026-06-03 | 2026-06-03 | 220 | Credit Card | Completed |
| RNT-10002 | 2 | VEH-110 | 2 | 2026-01-26 | 2026-01-27 | 2026-01-27 | 90 | Credit Card | Active |
| RNT-10003 | 3 | VEH-109 | 3 | 2026-10-16 | 2026-10-23 | 2026-10-23 | 392 | Cash | Completed |
| RNT-10004 | 4 | VEH-112 | 2 | 2026-07-03 | 2026-07-08 | 2026-07-08 | 550 | Credit Card | Late Return |

#### Table 3F: `ADD_ON`
| add_on_id (PK) | add_on_name |
| :--- | :--- |
| 1 | Roof Rack |
| 2 | GPS |
| 3 | Insurance |

#### Table 3G: `RENTAL_ADD_ON` (Junction Table)
| rental_id (PK, FK) | add_on_id (PK, FK) |
| :--- | :--- |
| RNT-10002 | 1 |
| RNT-10003 | 2 |
| RNT-10003 | 3 |
| RNT-10004 | 2 |

---

## 3. Raw-to-Target Field Mapping & Phase IV Cleaning Checklist

| # | Raw CSV Column | Target Table | Target Column | Action / Phase IV Type Conversion & Cleaning Rule |
| :--- | :--- | :--- | :--- | :--- |
| 1 | `rental_id` | `RENTAL` | `rental_id` | Keep as text primary key; remove 8 exact duplicate rows before loading. |
| 2 | `customer_code` | `CUSTOMER` | `customer_code` | Deduplicate into `CUSTOMER` table and assign surrogate `customer_id` PK. |
| 3 | `customer_type` | `CUSTOMER` | `customer_type` | Standardize casing (`Corporate`, `Individual`, `VIP`). |
| 4 | `vehicle_id` | `VEHICLE` | `vehicle_id` | Deduplicate into `VEHICLE` table as primary key. |
| 5 | `vehicle_model` | `VEHICLE` | `vehicle_model` | Map directly to `VEHICLE.vehicle_model`. |
| 6 | `vehicle_category` | `VEHICLE_CATEGORY` | `category_name` | Normalize 15 spelling/casing variants (`suv`, `S.U.V.`, `Saloon`, `Hatchback`, `Four-Wheel Drive`) into canonical categories (`SUV`, `Sedan`, `Van`, `Compact`, `4x4`) and link via `category_id` FK. |
| 7 | `pickup_district` | `LOCATION` | `district_name` | Normalize 17 spelling/casing variants (`KGL`, `kigali city`, `Kicukiro Dist.`, `Nyarugenge Dist`) into canonical districts (`Kigali City`, `Gasabo`, `Kicukiro`, `Nyarugenge`, `Musanze`, `Rubavu`) and link via `location_id` FK. |
| 8 | `pickup_date` | `RENTAL` | `pickup_date` | Parse mixed formats (`YYYY-MM-DD` and 15 `DD/MM/YYYY` strings) and convert text to `DATE`. |
| 9 | `expected_return_date` | `RENTAL` | `expected_return_date` | Convert ISO text string to `DATE`. |
| 10 | `actual_return_date` | `RENTAL` | `actual_return_date` | Convert ISO text string to `DATE`; preserve 18 blank values as `NULL` (for active/ongoing rentals). |
| 11 | `daily_rate` | `VEHICLE` | `daily_rate` | Strip text/currency symbols (`$`, `/day`, `USD` on 45 rows) and convert text to `NUMBER`. |
| 12 | `total_amount` | `RENTAL` | `total_amount` | Strip currency symbols (`$`, `.00` text formatting on 22 rows) and convert text to `NUMBER`. |
| 13 | `payment_method` | `RENTAL` | `payment_method` | Standardize casing/labels (`mobile money` → `Mobile Money`, `Card` → `Credit Card`). |
| 14 | `rental_status` | `RENTAL` | `rental_status` | Standardize casing (`completed` → `Completed`). |
| 15 | `add_ons` | `ADD_ON` & `RENTAL_ADD_ON` | `add_on_name`, `(rental_id, add_on_id)` | Split comma-separated lists (`GPS, Insurance`), ignore `None` and 86 blank strings, populate `ADD_ON` lookup, and insert pairs into `RENTAL_ADD_ON`. |
