# Phase VII Innovation — Power BI Analytics & Audit Dashboard

## Overview
This deliverable connects **Power BI Desktop (64-bit)** to the Oracle Pluggable Database **`D_20251SEN243_JANVIERE_RENT_DB`** (schema: **`JANVIERE_ADMIN`**) to visualize fleet operations, district rental revenue, vehicle availability, and database DML audit trigger enforcement (`RENTAL_AUDIT_LOG`).

## Connection Details
- **Database / PDB:** `D_20251SEN243_JANVIERE_RENT_DB`
- **Schema:** `JANVIERE_ADMIN`
- **Authentication:** Use `<your_password>` in documentation and configuration examples (never commit real passwords).

## Loaded Tables & Views
- **Tables:** `VEHICLES`, `VEHICLE_CATEGORIES`, `RENTALS`, `PAYMENTS`, `CUSTOMERS`, `RENTAL_AUDIT_LOG`
- **Views:** `VW_DISTRICT_REVENUE_SUMMARY`, `VW_FLEET_AVAILABILITY`, `VW_RENTAL_SUMMARY`

## Dashboard Highlights
- **KPI Summary Cards:** Total Fleet Vehicles (`12`), Total Rentals (`520`), Gross Rental Revenue (`226.70K`), and Denied Audit Attempts (`STATUS = "DENIED"`).
- **Revenue by District (`VW_DISTRICT_REVENUE_SUMMARY`):** Clustered column chart comparing `GROSS_RENTAL_REVENUE` across `PICKUP_DISTRICT` (`Musanze`, `Gasabo`, `Nyarugenge`, `Rubavu`, `Kicukiro`, `Kigali`).
- **Fleet Availability (`VW_FLEET_AVAILABILITY` / `VEHICLES`):** Donut chart showing vehicle distribution by `STATUS`.
- **Audit Log Enforcement (`RENTAL_AUDIT_LOG`):** Detail table displaying `AUDIT_ID` (set to *Don't summarize*), `DB_USER`, `DETAILS`, `OPERATION`, `STATUS` (`DENIED` vs. `ALLOWED`), and `TABLE_NAME`.

## Visual Evidence
![Power BI Dashboard Overview](screenshots/powerbi_dashboard_overview.png)

## Deliverables in `innovation/`
- `vehicle_rental_dashboard.pbix` — Saved Power BI report connected to `D_20251SEN243_JANVIERE_RENT_DB`
- `screenshots/powerbi_dashboard_overview.png` — Dashboard visual evidence
- `README.md` — Phase VII solution documentation