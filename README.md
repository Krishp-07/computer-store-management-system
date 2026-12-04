# Computer Store Management System (CSMS)

A full-stack web application designed to manage all core business operations of a computer hardware retail and wholesale outlet. It handles inventory, suppliers, retail and wholesale customers, online and offline sales, automated billing, and monthly profit reporting from a single platform.

---

## 1. Project Overview

### Tech Stack at a Glance

| Layer | Technology |
| :--- | :--- |
| **Backend** | Node.js + Express.js (`server.js`, port `3001`) |
| **Database** | MySQL (`computer_store_db`) |
| **Frontend** | Vanilla HTML / CSS / JavaScript (`frontend.html` \| `user.html`) |
| **DB Driver** | `mysql2/promise` (async/await) |
| **Package Manager** | npm |

### Key Features
- **Admin Panel** with full CRUD operations across all core entities
- **Customer-Facing Portal (`TechStore`)** for self-service shopping (catalog, cart, batch checkout, and order history)
- **Dual Sales Channels:** Online (retail) and Offline (wholesale)
- **Automatic Stock Management** on every sale, purchase, and cancellation
- **Transactional Concurrency Safety** using `SELECT ... FOR UPDATE` row locking
- **Automated Billing:** 18% GST calculation for retail bills; wholesale discount + 18% GST for wholesale bills
- **Executive Dashboard:** KPIs, low-stock/out-of-stock alerts, top-selling products (filterable by timeframe), and recent purchases
- **Monthly Sales Report:** Per-product revenue, estimated cost, profit, and margin analysis

---

## 2. Installation & Setup

### 2.1 Prerequisites

| Software | Version | Purpose |
| :--- | :--- | :--- |
| **Node.js** | 18+ | Runtime for the backend server |
| **npm** | 9+ | Package manager (bundled with Node.js) |
| **MySQL** | 8.0+ | Relational database |
| **Modern Browser** | Chrome / Edge / Firefox | Access the web interfaces |

### 2.2 Database Setup
Open MySQL Workbench or the MySQL CLI and run the following scripts in order:

1. Run [`combined_ordered.sql`](./combined_ordered.sql) — creates the `computer_store_db` database, tables, seed data, stored procedure (`generate_bill`), and trigger (`update_stock_after_sale`).
2. *(Optional)* Run [`insertion.sql`](./insertion.sql) — populates additional sample `online_sales`, `offline_sales`, and billing records.

> **Note — Environment Configuration:**  
> Copy [`.env.example`](./.env.example) to `.env` and fill in your local MySQL and admin credentials before starting:
> ```env
> DB_HOST=localhost
> DB_USER=root
> DB_PASSWORD=your_mysql_password
> DB_NAME=computer_store_db
> ADMIN_USER=admin
> ADMIN_PASS=your_admin_password
> ```

### 2.3 Backend Setup
Open a terminal in the project folder and run:

```bash
npm install
npm start
```

You should see:

```text
✅ Server running on http://localhost:3001
   Admin panel  →  http://localhost:3001/
   Customer portal →  http://localhost:3001/user
```

For development with auto-reload (requires `nodemon`):

```bash
npm run dev
```

*(Optional first-run check)* Visit `http://localhost:3001/api/setup` once to consolidate any duplicate `stock` rows and initialize zero-quantity rows for products without stock entries.

---

## 3. Database Schema

The application uses **`computer_store_db`**, defined in [`combined_ordered.sql`](./combined_ordered.sql), across catalogue, customer, and transaction domains (plus `customer`, `sales`, and `bill` tables included in the SQL scripts).

### 3.1 Catalogue Tables

#### `supplier`
| Column | Type | Description |
| :--- | :--- | :--- |
| `supplier_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `name` | `VARCHAR(50)` | Contact name |
| `phone` | `VARCHAR(15)` | Phone number |
| `email` | `VARCHAR(50)` | Email (optional) |
| `company_name` | `VARCHAR(50)` | Business name |

#### `product`
| Column | Type | Description |
| :--- | :--- | :--- |
| `product_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `product_name` | `VARCHAR(100)` | Full product name |
| `brand` | `VARCHAR(50)` | Brand / manufacturer |
| `category` | `VARCHAR(50)` | Category (e.g., Computer, Accessory, Storage) |
| `price` | `INT` | Selling price (INR) |

#### `stock`
| Column | Type | Description |
| :--- | :--- | :--- |
| `stock_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `product_id` | `INT FK` | References `product(product_id)` |
| `available_quantity` | `INT` | Current on-hand units |

#### `purchase`
| Column | Type | Description |
| :--- | :--- | :--- |
| `purchase_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `supplier_id` | `INT FK` | References `supplier(supplier_id)` |
| `product_id` | `INT FK` | References `product(product_id)` |
| `quantity` | `INT` | Units purchased |
| `purchase_date` | `DATE` | Date of purchase |

### 3.2 Customer Tables

#### `retail_customer` *(online buyers)*
| Column | Type | Description |
| :--- | :--- | :--- |
| `retail_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `name` | `VARCHAR(50)` | Customer name |
| `phone` | `VARCHAR(15)` | Phone number (used as login key) |
| `email` | `VARCHAR(50)` | Email |
| `address` | `VARCHAR(100)` | Delivery address |

#### `wholesale_customer` *(offline buyers)*
| Column | Type | Description |
| :--- | :--- | :--- |
| `wholesale_id` | `INT PK AUTO_INCREMENT` | Unique identifier |
| `business_name` | `VARCHAR(100)` | Company name |
| `contact_person` | `VARCHAR(50)` | Primary contact |
| `phone` | `VARCHAR(15)` | Phone number |
| `email` | `VARCHAR(50)` | Email (optional) |
| `address` | `VARCHAR(100)` | Business address |
| `discount_percent` | `INT` | Flat discount % applied to offline purchases |

### 3.3 Transaction Tables

#### `online_sales` & `retail_bill`
| Table | Key Columns | Notes |
| :--- | :--- | :--- |
| `online_sales` | `online_sale_id`, `retail_id`, `product_id`, `quantity`, `sale_date`, `payment_method` | One row per item sold online |
| `retail_bill` | `bill_id`, `online_sale_id`, `total_amount`, `gst` | Auto-created; `GST = 18%` of subtotal |

#### `offline_sales` & `wholesale_bill`
| Table | Key Columns | Notes |
| :--- | :--- | :--- |
| `offline_sales` | `offline_sale_id`, `wholesale_id`, `product_id`, `quantity`, `sale_date`, `payment_method` | One row per wholesale item |
| `wholesale_bill` | `bill_id`, `offline_sale_id`, `discount`, `gst`, `total_amount` | Discount applied first, then `18%` GST on discounted amount |

---

## 4. Admin Panel (`frontend.html`)

Access **`http://localhost:3001/`** — protected by an admin login screen (configured via `ADMIN_USER` and `ADMIN_PASS` in `.env`).

- **Dashboard:** Summary KPIs (suppliers, products, retail & wholesale customers, online & offline sales, channel revenue), low-stock (`<= 5`) and out-of-stock (`= 0`) counts, Top 5 Products (filterable by All-Time, This Month, or custom month/year), and Recent Purchases.
- **View All Tables:** Inspect database tables directly from the admin UI.
- **Suppliers:** View, add, edit, and delete suppliers (deletion blocked if linked purchases exist).
- **Products:** View products with live stock, add products (auto-creates a `0`-quantity `stock` row), edit details, and delete products (blocked if linked to sales or purchases).
- **Stock:** Read-only view sorted by lowest stock quantity first.
- **Purchases:** Record supplier purchases (auto-increments stock) or delete purchases (restores stock).
- **Retail Customers:** Full CRUD for online buyers (deleting a customer cascades cleanly to their online sales and retail bills).
- **Wholesale Customers:** Full CRUD for wholesale buyers with custom `discount_percent` (deletion blocked if offline sales exist).
- **Online & Offline Sales:** Place single-item retail or wholesale orders with stock validation and automatic bill generation; deleting a sale removes its bill and restores stock.
- **Monthly Sales Report:** Select any month and year to view per-product online/offline units, revenue, estimated cost, profit, margin %, and period totals.

---

## 5. Customer Portal (`user.html`)

Access **`http://localhost:3001/user`** — no pre-registration required.

1. **Login & Registration Flow:**
   - Customer enters **Name** and **Phone** on the login screen.
   - Returning phone numbers log in immediately via `POST /api/user/login`.
   - New phone numbers prompt for **Email** and **Address** to complete registration via `POST /api/user/register`.
2. **Shopping & Cart:**
   - Browse the product catalogue with brand, category, price, and live stock availability.
   - Add items to the cart, review per-item pricing (with 18% GST), select a payment method, and check out.
3. **Atomic Batch Checkout (`POST /api/online-sales/batch`):**
   - Processes the entire cart in a single MySQL transaction. If any item fails (e.g., insufficient stock), the entire order is rolled back so no partial charges or stock deductions occur.
4. **Order Confirmation & History:**
   - Displays order confirmation details, clears the cart automatically, and lets customers view past orders.

---

## 6. Billing & Pricing Logic

### 6.1 Retail Bill (Online Sales)
| Step | Formula |
| :--- | :--- |
| **Subtotal** | `product.price * quantity` |
| **GST** | `subtotal * 0.18` (18%) |
| **Total Amount** | `subtotal + GST` |

### 6.2 Wholesale Bill (Offline Sales)
| Step | Formula |
| :--- | :--- |
| **Subtotal** | `product.price * quantity` |
| **Discount Amount** | `subtotal * (customer.discount_percent / 100)` |
| **After Discount** | `subtotal - discount_amount` |
| **GST** | `after_discount * 0.18` (18%) |
| **Total Amount** | `after_discount + GST` |

### 6.3 Monthly Report — Profit Estimation
Because the `purchase` table does not store a `purchase_price` column, cost of goods is estimated at **70%** of the selling price:

| Metric | Formula |
| :--- | :--- |
| **Estimated Cost** | `AVG(selling_price) * 0.70 * units_sold` |
| **Profit** | `revenue - estimated_cost` |
| **Margin %** | `(profit / revenue) * 100` |

---

## 7. Stock Management & Concurrency Safety

Stock levels are updated automatically across all inventory operations:

| Action | Stock Effect |
| :--- | :--- |
| New product added | `+0` (creates `stock` row at `0`) |
| Purchase recorded | `+ quantity` |
| Purchase deleted | `- quantity` |
| Online sale placed | `- quantity` (row-locked transaction) |
| Online sale deleted | `+ quantity` (restored on deletion) |
| Offline sale placed | `- quantity` (row-locked transaction) |
| Offline sale deleted | `+ quantity` (restored on deletion) |

> All sale endpoints use `SELECT available_quantity FROM stock WHERE product_id = ? FOR UPDATE` inside a MySQL transaction to prevent overselling under concurrent requests.

---

## 8. API Endpoints

| Method | Endpoint | Description |
| :--- | :--- | :--- |
| `GET` | `/api/health` | Health check |
| `GET` | `/api/setup` | Consolidate stock rows and initialize missing product stock |
| `GET` | `/api/dashboard` | Dashboard KPIs, top products, recent purchases |
| `GET` | `/api/monthly-sales` | Monthly sales & profit report (`?year=YYYY&month=M`) |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/suppliers` | Supplier CRUD |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/products` | Product CRUD + stock lookup |
| `GET` | `/api/stock` | View stock sorted by lowest quantity |
| `GET` / `POST` / `DELETE` | `/api/purchases` | Purchase history, recording, and deletion |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/retail-customers` | Retail customer CRUD |
| `GET` / `POST` / `PUT` / `DELETE` | `/api/wholesale-customers` | Wholesale customer CRUD |
| `GET` / `POST` / `DELETE` | `/api/online-sales` | Online sales & retail bills |
| `POST` | `/api/online-sales/batch` | Transactional multi-item cart checkout |
| `GET` / `POST` / `DELETE` | `/api/offline-sales` | Offline sales & wholesale bills |
| `POST` | `/api/user/login` | Customer portal login |
| `POST` | `/api/user/register` | Customer portal registration |
| `POST` | `/api/admin/login` | Admin panel authentication |

---

## 9. Project File Structure

```text
csms/
├── server.js                 # Main Express application — all API routes and DB logic
├── frontend.html             # Admin panel UI (served at /)
├── user.html                 # Customer shopping portal UI (served at /user)
├── package.json              # npm manifest (express, mysql2, cors)
├── package-lock.json         # Dependency lockfile
├── .env.example              # Environment variable template for DB & admin credentials
├── combined_ordered.sql      # Database, schema, seed data, stored procedure & trigger
├── insertion.sql             # Bulk sample sales & billing inserts
├── 40_queries.sql            # 40 reference SQL queries (DDL, DML, joins, views, etc.)
└── DBMS_Project_Report.docx  # DBMS project report document
```

---

## 10. Troubleshooting

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| Cannot connect to database | Incorrect `.env` / DB config values | Copy `.env.example` to `.env` and set `DB_HOST`, `DB_USER`, `DB_PASSWORD`, and `DB_NAME` |
| Stock not updating after purchase | Duplicate `stock` rows from legacy inserts | Visit `http://localhost:3001/api/setup` once to consolidate rows |
| Insufficient stock error on valid sale | Multiple `stock` rows for the same product | Visit `http://localhost:3001/api/setup` to consolidate |
| Admin login fails | Wrong or missing admin credentials | Check `ADMIN_USER` and `ADMIN_PASS` in `.env` |
| Cannot delete supplier | Linked `purchase` records exist | Delete linked purchases first, then delete the supplier |
| Cannot delete product | Linked sales or purchases exist | Remove linked sales and purchases first |
| Customer portal shows `0` stock | Products added before setup was run | Visit `/api/setup` or record a purchase for the product |

---

## 11. Security Notes

- Move database credentials and admin credentials out of `server.js` into environment variables (e.g., `.env` + `.gitignore`).
- Add input validation/sanitization middleware (such as `express-validator`).
- Use HTTPS (SSL/TLS) in production.
- Replace client-side login state with proper server-side sessions or JWT authentication.
- Rate-limit login endpoints (`/api/admin/login`, `/api/user/login`) to prevent brute-force attempts.
- Restrict CORS origins instead of using the wildcard `cors()` configuration.

---

## 12. Quick Reference

```bash
cd csms
npm install
node server.js
```

> Ensure MySQL is running and `server.js` is started before opening `http://localhost:3001/` or `http://localhost:3001/user` in a browser.
