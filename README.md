# SplitYatra — Smart Ride Cost Calculation & Fair Payment Splitting Platform

A full-stack, production-grade **Car & Bike Pooling Cost-Sharing Platform** engineered for Indian road trips. Every calculation, route optimization, fair-split invariant check, invitation link, UPI webhook verification flow, and dispute resolution workflow runs end-to-end against a real 14-table relational database.

> **DEMO MODE:** Simulated Toll/UPI Webhook Verification is active by default so the platform runs cleanly without paid Google Maps/Toll API keys or live merchant UPI credentials. No real money is transferred.

---

## Tech Stack
- **Frontend:** React 18 (Vite) + Tailwind CSS + Lucide Icons + Leaflet / OpenStreetMap + QRCode (`qrcode.react`)
- **Backend:** Node.js (Express) REST API + JWT Auth + bcryptjs + Role-Based Access Control (`driver`, `passenger`, `admin`)
- **Database:** 14 normalized tables running out-of-the-box on **SQLite** (`node:sqlite` built into Node 24) with a complete **MySQL 8.0+** schema ready in [`backend/schema.sql`](./backend/schema.sql)

---

## Quick Start (One-Command Setup)

From the root directory:

### 1. Install Dependencies (already done if cloned with modules)
```powershell
npm --prefix backend install; npm --prefix frontend install
```

### 2. Seed Database (Optional — auto-seeds on first server boot)
```powershell
node backend/seed.js --force
```

### 3. Start Backend & Frontend
```powershell
# Terminal 1 — Backend API (http://localhost:4000)
npm --prefix backend start

# Terminal 2 — Frontend App (http://localhost:5173)
npm --prefix frontend run dev
```

Open **http://localhost:5173** in your browser.

---

## Pre-Seeded Demo Credentials

| Role | Name | Email | Password |
|---|---|---|---|
| **Driver** | Arjun Reddy | `arjun@splityatra.in` | `Demo@123` |
| **Passenger** | Priya Nair | `priya@splityatra.in` | `Demo@123` |
| **Passenger** | Rohit Verma | `rohit@splityatra.in` | `Demo@123` |
| **Passenger** | Sneha Kulkarni | `sneha@splityatra.in` | `Demo@123` |
| **Passenger** | Karthik Rao | `karthik@splityatra.in` | `Demo@123` |
| **Admin** | Ananya Sharma | `admin@splityatra.in` | `Admin@123` |

---

## Pre-Seeded Shareable Test Links

### Common Ride Invitation Links (`/join/:invite_slug`)
- **Own SUV (Hyderabad → Vijayawada, NH-65, 4 tolls, 4 passengers):** http://localhost:5173/join/hyd-vja-101
- **Rental SUV (Bengaluru → Mysuru, NH-275, fuel NOT included):** http://localhost:5173/join/blr-mys-202
- **Bike Pool (Hyderabad → Warangal, Royal Enfield Classic 350, ₹0 toll):** http://localhost:5173/join/hyd-wgl-303

### Individual Passenger Payment Links (`/pay/:payment_slug`)
- **Verified Paid (with GST-style Receipt):** http://localhost:5173/pay/pay-hyd-priya-01
- **Processing (ready to test Webhook Simulator):** http://localhost:5173/pay/pay-hyd-rohit-02
- **Pending (with Open Toll Dispute):** http://localhost:5173/pay/pay-hyd-sneha-03
- **Pending (ready for full UPI checkout):** http://localhost:5173/pay/pay-hyd-karthik-04

---

## Database Schema (14 Normalized Tables)
1. `users`
2. `vehicles`
3. `fuel_prices`
4. `rides`
5. `ride_passengers`
6. `pickup_locations`
7. `dropoff_locations`
8. `route_details`
9. `toll_places`
10. `journey_expenses`
11. `fare_breakdowns`
12. `payment_transactions`
13. `disputes`
14. `notifications`

### Migrating to MySQL 8.0+
Import [`backend/schema.sql`](./backend/schema.sql) into MySQL and configure `backend/.env` based on `backend/.env.example`.

---

## Core Mathematical & Security Guarantees
- **Own Transport:** `Rental = ₹0`; `Total = Fuel + Tolls + Detours + Parking + Other`.
- **Rental Transport:** `Rental Cost` is **always added** to total budget. When `fuel_included_in_rental = true`, `Base Fuel = ₹0` (no double-counting).
- **Detour Attribution:** Off-corridor detours within 2.5 km are clustered and split among co-causing passengers — never double-counted.
- **Invariant Check:** Largest-remainder rupee rounding guarantees `sum(passenger_payable) + driver_share === total_allocated_cost`.
- **UPI Anti-Spoofing:** Clicking Pay or scanning a QR code **never** marks a transaction `Successful`. Status moves to `Processing` and requires a server-side webhook verification callback (`POST /api/payments/webhook/verify`) before becoming `Successful` and issuing a receipt.

