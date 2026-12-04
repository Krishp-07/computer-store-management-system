//express → creates server
//mysql2/promise → connects to MySQL using async/await
//cors → allows frontend to call backend
//path → helps find file paths (like HTML files)

const express = require('express');
const mysql = require('mysql2/promise');
const cors = require('cors');
const path = require('path');

if (typeof process.loadEnvFile === 'function') {
    try {
        process.loadEnvFile(path.join(__dirname, '.env'));
    } catch {
        // Ignore when .env is absent and rely on process environment variables
    }
}

const app = express();
const PORT = 3001;

app.use(cors());
app.use(express.json());

// ─── SERVE FRONTENDS ─────────────────────────────────────────
// Admin panel
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'frontend.html'));
});

// Customer portal  ← NEW
app.get('/user', (req, res) => {
    res.sendFile(path.join(__dirname, 'user.html'));
});

// ─── DB CONFIG ───────────────────────────────────────────────
const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || '',
    database: process.env.DB_NAME || 'computer_store_db',
    dateStrings: true
};

async function getDB() {
    return mysql.createConnection(dbConfig);
}

// ─── HEALTH CHECK ────────────────────────────────────────────
app.get('/api/health', (req, res) => res.json({ status: 'ok' }));

// ============================================================
//  SETUP — ensure stock table rows exist for all products
// ============================================================
app.get('/api/setup', async (req, res) => {
    const db = await getDB();
    try {

        await db.query(`
            CREATE TEMPORARY TABLE IF NOT EXISTS _stock_consolidated AS
            SELECT product_id, SUM(available_quantity) AS total_qty
            FROM stock
            GROUP BY product_id
        `);

        // ── STEP 2: Wipe the stock table (safe because we have the data in temp)
        await db.query('DELETE FROM stock');

        // ── STEP 3: Re-insert one clean row per product with the correct total
        await db.query(`
            INSERT INTO stock (product_id, available_quantity)
            SELECT product_id, total_qty FROM _stock_consolidated
        `);

        await db.query('DROP TEMPORARY TABLE IF EXISTS _stock_consolidated');

        // ── STEP 4: Add a zero-quantity row for any product that had no stock at all
        await db.query(`
            INSERT INTO stock (product_id, available_quantity)
            SELECT p.product_id, 0 FROM product p
            WHERE NOT EXISTS (
                SELECT 1 FROM stock s WHERE s.product_id = p.product_id
            )
        `);

        await db.end();
        res.json({ message: 'Setup complete' });
    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ============================================================
//  SUPPLIERS
// ============================================================
app.get('/api/suppliers', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query('SELECT * FROM supplier ORDER BY supplier_id DESC');
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

app.post('/api/suppliers', async (req, res) => {
    const { name, phone, email, company_name } = req.body;
    const db = await getDB();
    try {
        const [r] = await db.query(
            'INSERT INTO supplier (name,phone,email,company_name) VALUES (?,?,?,?)',
            [name, phone, email || null, company_name]
        );
        await db.end();
        res.json({ id: r.insertId, message: 'Supplier added' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.put('/api/suppliers/:id', async (req, res) => {
    const { name, phone, email, company_name } = req.body;
    const db = await getDB();
    try {
        await db.query(
            'UPDATE supplier SET name=?,phone=?,email=?,company_name=? WHERE supplier_id=?',
            [name, phone, email || null, company_name, req.params.id]
        );
        await db.end();
        res.json({ message: 'Supplier updated' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.delete('/api/suppliers/:id', async (req, res) => {
    const db = await getDB();
    try {
        // Check for dependent purchases first
        const [[{ cnt }]] = await db.query(
            'SELECT COUNT(*) AS cnt FROM purchase WHERE supplier_id = ?',
            [req.params.id]
        );
        if (cnt > 0) {
            await db.end();
            return res.status(400).json({
                error: `Cannot delete: this supplier has ${cnt} purchase record(s) linked to them. Delete those purchases first.`
            });
        }
        await db.query('DELETE FROM supplier WHERE supplier_id=?', [req.params.id]);
        await db.end();
        res.json({ message: 'Supplier deleted' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

// ============================================================
//  PRODUCTS
// ============================================================
app.get('/api/products', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query(`
            SELECT p.*, COALESCE(s.available_quantity, 0) AS stock
            FROM product p
            LEFT JOIN stock s ON s.product_id = p.product_id
            ORDER BY p.product_id DESC
        `);
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

app.post('/api/products', async (req, res) => {
    const { product_name, brand, category, price } = req.body;
    const db = await getDB();
    try {
        const [r] = await db.query(
            'INSERT INTO product (product_name,brand,category,price) VALUES (?,?,?,?)',
            [product_name, brand, category, price]
        );
        // ✅ Create stock row immediately with 0 quantity
        await db.query(
            'INSERT IGNORE INTO stock (product_id, available_quantity) VALUES (?, 0)',
            [r.insertId]
        );
        await db.end();
        res.json({ id: r.insertId, message: 'Product added' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.put('/api/products/:id', async (req, res) => {
    const { product_name, brand, category, price } = req.body;
    const db = await getDB();
    try {
        await db.query(
            'UPDATE product SET product_name=?,brand=?,category=?,price=? WHERE product_id=?',
            [product_name, brand, category, price, req.params.id]
        );
        await db.end();
        res.json({ message: 'Product updated' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.delete('/api/products/:id', async (req, res) => {
    const db = await getDB();
    try {
        // Check all tables that reference product_id
        const [[{ s }]] = await db.query('SELECT COUNT(*) AS s FROM online_sales  WHERE product_id = ?', [req.params.id]);
        const [[{ o }]] = await db.query('SELECT COUNT(*) AS o FROM offline_sales WHERE product_id = ?', [req.params.id]);
        const [[{ p }]] = await db.query('SELECT COUNT(*) AS p FROM purchase      WHERE product_id = ?', [req.params.id]);
        const total = s + o + p;
        if (total > 0) {
            await db.end();
            return res.status(400).json({
                error: `Cannot delete: this product is linked to ${s} online sale(s), ${o} offline sale(s), and ${p} purchase(s). Remove those records first.`
            });
        }
        // Safe to delete stock row and product
        await db.query('DELETE FROM stock   WHERE product_id=?', [req.params.id]);
        await db.query('DELETE FROM product WHERE product_id=?', [req.params.id]);
        await db.end();
        res.json({ message: 'Product deleted' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

// ============================================================
//  STOCK
// ============================================================
app.get('/api/stock', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query(`
            SELECT s.stock_id, s.available_quantity,
                   p.product_id, p.product_name, p.brand, p.category, p.price
            FROM stock s
            JOIN product p ON p.product_id = s.product_id
            ORDER BY s.available_quantity ASC
        `);
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

// ============================================================
//  PURCHASES — ✅ FIXED: Updates stock quantity in Node.js
// ============================================================
app.get('/api/purchases', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query(`
            SELECT pu.*, s.name, s.company_name,
                   p.product_name, p.brand, p.price
            FROM purchase pu
            JOIN supplier s ON s.supplier_id = pu.supplier_id
            JOIN product  p ON p.product_id  = pu.product_id
            ORDER BY pu.purchase_id DESC
        `);
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

app.post('/api/purchases', async (req, res) => {
    const { supplier_id, product_id, quantity, purchase_date } = req.body;
    const db = await getDB();
    try {
        const qty = parseInt(quantity);

        // Insert purchase record
        const [r] = await db.query(
            'INSERT INTO purchase (supplier_id,product_id,quantity,purchase_date) VALUES (?,?,?,?)',
            [supplier_id, product_id, qty, purchase_date]
        );

        // ── BUG FIX: stock table has no UNIQUE constraint on product_id, so
        //   "ON DUPLICATE KEY UPDATE" never fired — every purchase was creating
        //   a new duplicate stock row instead of incrementing the existing one.
        //   Fix: UPDATE the existing row; if no row exists yet, INSERT one.
        const [upd] = await db.query(
            'UPDATE stock SET available_quantity = available_quantity + ? WHERE product_id = ?',
            [qty, product_id]
        );
        if (upd.affectedRows === 0) {
            // No stock row yet for this product — create it
            await db.query(
                'INSERT INTO stock (product_id, available_quantity) VALUES (?, ?)',
                [product_id, qty]
            );
        }

        await db.end();
        res.json({ id: r.insertId, message: 'Purchase recorded & stock updated' });
    } catch (e) {
        await db.end();
        res.status(400).json({ error: e.message });
    }
});

// ============================================================
//  DELETE PURCHASE (also restores stock)
// ============================================================
app.delete('/api/purchases/:id', async (req, res) => {
    const db = await getDB();
    try {
        // Fetch purchase so we know qty and product_id to restore stock
        const [rows] = await db.query(
            'SELECT product_id, quantity FROM purchase WHERE purchase_id = ?',
            [req.params.id]
        );
        if (!rows.length) {
            await db.end();
            return res.status(404).json({ error: 'Purchase not found' });
        }
        const { product_id, quantity } = rows[0];

        // Restore stock
        await db.query(
            'UPDATE stock SET available_quantity = available_quantity - ? WHERE product_id = ?',
            [quantity, product_id]
        );

        // Delete the purchase record
        await db.query('DELETE FROM purchase WHERE purchase_id = ?', [req.params.id]);

        await db.end();
        res.json({ message: 'Purchase deleted and stock restored' });
    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ============================================================
//  RETAIL CUSTOMERS
// ============================================================
app.get('/api/retail-customers', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query('SELECT * FROM retail_customer ORDER BY retail_id DESC');
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

app.post('/api/retail-customers', async (req, res) => {
    const { name, phone, email, address } = req.body;
    const db = await getDB();
    try {
        const [r] = await db.query(
            'INSERT INTO retail_customer (name,phone,email,address) VALUES (?,?,?,?)',
            [name, phone, email || null, address || null]
        );
        await db.end();
        res.json({ id: r.insertId, message: 'Retail customer added' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.put('/api/retail-customers/:id', async (req, res) => {
    const { name, phone, email, address } = req.body;
    const db = await getDB();
    try {
        await db.query(
            'UPDATE retail_customer SET name=?,phone=?,email=?,address=? WHERE retail_id=?',
            [name, phone, email || null, address || null, req.params.id]
        );
        await db.end();
        res.json({ message: 'Retail customer updated' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.delete('/api/retail-customers/:id', async (req, res) => {
    const db = await getDB();
    try {
        await db.beginTransaction();

        // 1️⃣ Delete retail_bill rows linked to this customer's online sales
        await db.query(`
            DELETE rb FROM retail_bill rb
            JOIN online_sales os ON os.online_sale_id = rb.online_sale_id
            WHERE os.retail_id = ?
        `, [req.params.id]);

        // 2️⃣ Delete the online_sales rows for this customer
        await db.query('DELETE FROM online_sales WHERE retail_id = ?', [req.params.id]);

        // 3️⃣ Delete the customer
        await db.query('DELETE FROM retail_customer WHERE retail_id = ?', [req.params.id]);

        await db.commit();
        await db.end();
        res.json({ message: 'Retail customer and all linked sales deleted' });
    } catch (e) {
        await db.rollback();
        await db.end();
        res.status(400).json({ error: e.message });
    }
});

// ============================================================
//  WHOLESALE CUSTOMERS
// ============================================================
app.get('/api/wholesale-customers', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query('SELECT * FROM wholesale_customer ORDER BY wholesale_id DESC');
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

app.post('/api/wholesale-customers', async (req, res) => {
    const { business_name, contact_person, phone, email, address, discount_percent } = req.body;
    const db = await getDB();
    try {
        const [r] = await db.query(
            'INSERT INTO wholesale_customer (business_name,contact_person,phone,email,address,discount_percent) VALUES (?,?,?,?,?,?)',
            [business_name, contact_person, phone, email || null, address || null, discount_percent]
        );
        await db.end();
        res.json({ id: r.insertId, message: 'Wholesale customer added' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.put('/api/wholesale-customers/:id', async (req, res) => {
    const { business_name, contact_person, phone, email, address, discount_percent } = req.body;
    const db = await getDB();
    try {
        await db.query(
            'UPDATE wholesale_customer SET business_name=?,contact_person=?,phone=?,email=?,address=?,discount_percent=? WHERE wholesale_id=?',
            [business_name, contact_person, phone, email || null, address || null, discount_percent, req.params.id]
        );
        await db.end();
        res.json({ message: 'Wholesale customer updated' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

app.delete('/api/wholesale-customers/:id', async (req, res) => {
    const db = await getDB();
    try {
        const [[{ cnt }]] = await db.query(
            'SELECT COUNT(*) AS cnt FROM offline_sales WHERE wholesale_id = ?',
            [req.params.id]
        );
        if (cnt > 0) {
            await db.end();
            return res.status(400).json({
                error: `Cannot delete: this customer has ${cnt} offline sale(s) on record. Delete those sales first.`
            });
        }
        await db.query('DELETE FROM wholesale_customer WHERE wholesale_id=?', [req.params.id]);
        await db.end();
        res.json({ message: 'Wholesale customer deleted' });
    } catch (e) { await db.end(); res.status(400).json({ error: e.message }); }
});

// ============================================================
//  ONLINE SALES + RETAIL BILLS
// ============================================================
app.get('/api/online-sales', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query(`
            SELECT os.*,
                   rc.name AS customer_name, rc.phone AS customer_phone,
                   p.product_name, p.price, p.category,
                   rb.bill_id, rb.gst, rb.total_amount
            FROM online_sales os
            JOIN retail_customer rc ON rc.retail_id  = os.retail_id
            JOIN product p           ON p.product_id  = os.product_id
            LEFT JOIN retail_bill rb ON rb.online_sale_id = os.online_sale_id
            ORDER BY os.online_sale_id DESC
        `);
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

// ============================================================
//  OFFLINE SALES + WHOLESALE BILLS
// ============================================================
app.get('/api/offline-sales', async (req, res) => {
    const db = await getDB();
    try {
        const [rows] = await db.query(`
            SELECT ofs.*,
                   wc.business_name, wc.contact_person, wc.discount_percent,
                   p.product_name, p.price,
                   wb.bill_id, wb.discount, wb.gst, wb.total_amount
            FROM offline_sales ofs
            JOIN wholesale_customer wc ON wc.wholesale_id = ofs.wholesale_id
            JOIN product p             ON p.product_id    = ofs.product_id
            LEFT JOIN wholesale_bill wb ON wb.offline_sale_id = ofs.offline_sale_id
            ORDER BY ofs.offline_sale_id DESC
        `);
        await db.end();
        res.json(rows);
    } catch (e) { await db.end(); res.status(500).json({ error: e.message }); }
});

// ================= ONLINE SALES — single item (admin panel) =================
app.post('/api/online-sales', async (req, res) => {
    const { retail_id, product_id, quantity, sale_date, payment_method } = req.body;
    const db = await getDB();

    try {
        await db.beginTransaction();

        // ── BUG FIX: parse qty to integer BEFORE the stock comparison.
        //   Previously quantity was still a raw string from req.body when the
        //   check ran — JS coercion made it mostly work, but it could silently
        //   misfire (e.g. "10" < 9 → false even though 10 > 9 is correct).
        const qty = parseInt(quantity);
        if (isNaN(qty) || qty < 1) throw new Error('Quantity must be a positive number');

        // 🔒 Lock stock row
        const [[stockRow]] = await db.query(
            'SELECT available_quantity FROM stock WHERE product_id=? FOR UPDATE',
            [product_id]
        );

        if (!stockRow) throw new Error('Product not found in stock. Run Setup first.');
        if (stockRow.available_quantity < qty) {
            throw new Error(`Insufficient stock (available: ${stockRow.available_quantity}, requested: ${qty})`);
        }

        // Get product price
        const [[product]] = await db.query(
            'SELECT price FROM product WHERE product_id=?',
            [product_id]
        );

        const price = parseFloat(product.price);

        const subtotal = price * qty;
        const gst = +(subtotal * 0.18).toFixed(2);
        const total = +(subtotal + gst).toFixed(2);

        // Insert sale
        const [sale] = await db.query(
            `INSERT INTO online_sales 
            (retail_id, product_id, quantity, sale_date, payment_method)
            VALUES (?, ?, ?, ?, ?)`,
            [retail_id, product_id, qty, sale_date, payment_method]
        );

        // Insert bill
        await db.query(
            'INSERT INTO retail_bill (online_sale_id, gst, total_amount) VALUES (?, ?, ?)',
            [sale.insertId, gst, total]
        );

        // Update stock
        await db.query(
            'UPDATE stock SET available_quantity = available_quantity - ? WHERE product_id=?',
            [qty, product_id]
        );

        await db.commit();
        res.json({ message: 'Online sale successful', total });

    } catch (e) {
        await db.rollback();
        res.status(400).json({ error: e.message });
    } finally {
        await db.end();
    }
});

// ============================================================
//  NEW: BATCH ONLINE SALES — Customer portal cart checkout
//  POST /api/online-sales/batch
//  Body: { retail_id, items: [{product_id, quantity}], sale_date, payment_method }
//  Processes all items in ONE transaction. If any item fails
//  (e.g. insufficient stock) the entire order is rolled back.
// ============================================================
app.post('/api/online-sales/batch', async (req, res) => {
    const { retail_id, items, sale_date, payment_method } = req.body;

    if (!retail_id) return res.status(400).json({ error: 'retail_id is required' });
    if (!items || !Array.isArray(items) || items.length === 0)
        return res.status(400).json({ error: 'items array is required and must not be empty' });

    const db = await getDB();
    try {
        await db.beginTransaction();

        let grandTotal = 0;
        let grandGst = 0;

        for (const item of items) {
            const { product_id, quantity } = item;
            const qty = parseInt(quantity);

            if (!product_id || qty < 1) {
                throw new Error(`Invalid item: product_id=${product_id}, quantity=${quantity}`);
            }

            // 🔒 Lock & validate stock
            const [[stockRow]] = await db.query(
                'SELECT available_quantity FROM stock WHERE product_id=? FOR UPDATE',
                [product_id]
            );

            if (!stockRow) throw new Error(`Product #${product_id} not found in stock`);
            if (stockRow.available_quantity < qty) {
                throw new Error(`Insufficient stock for product #${product_id} (available: ${stockRow.available_quantity}, requested: ${qty})`);
            }

            // Get product price
            const [[product]] = await db.query(
                'SELECT price, product_name FROM product WHERE product_id=?',
                [product_id]
            );
            if (!product) throw new Error(`Product #${product_id} not found`);

            const price = parseFloat(product.price);
            const subtotal = price * qty;
            const gst = +(subtotal * 0.18).toFixed(2);
            const total = +(subtotal + gst).toFixed(2);

            // Insert online_sales record
            const [sale] = await db.query(
                `INSERT INTO online_sales (retail_id, product_id, quantity, sale_date, payment_method)
                 VALUES (?, ?, ?, ?, ?)`,
                [retail_id, product_id, qty, sale_date, payment_method]
            );

            // Insert retail_bill record
            await db.query(
                'INSERT INTO retail_bill (online_sale_id, gst, total_amount) VALUES (?, ?, ?)',
                [sale.insertId, gst, total]
            );

            // Deduct stock
            await db.query(
                'UPDATE stock SET available_quantity = available_quantity - ? WHERE product_id=?',
                [qty, product_id]
            );

            grandTotal += total;
            grandGst += gst;
        }

        await db.commit();

        res.json({
            message: `Batch order placed successfully (${items.length} item${items.length > 1 ? 's' : ''})`,
            items_count: items.length,
            total: +grandTotal.toFixed(2),
            gst: +grandGst.toFixed(2)
        });

    } catch (e) {
        await db.rollback();
        res.status(400).json({ error: e.message });
    } finally {
        await db.end();
    }
});

// ================= OFFLINE SALES (transactional) =================
app.post('/api/offline-sales', async (req, res) => {
    const { wholesale_id, product_id, quantity, sale_date, payment_method } = req.body;
    const db = await getDB();

    try {
        await db.beginTransaction();

        // ── BUG FIX: same qty string-vs-number issue as online sales
        const qty = parseInt(quantity);
        if (isNaN(qty) || qty < 1) throw new Error('Quantity must be a positive number');

        // 🔒 Lock stock row
        const [[stockRow]] = await db.query(
            'SELECT available_quantity FROM stock WHERE product_id=? FOR UPDATE',
            [product_id]
        );

        if (!stockRow) throw new Error('Product not found in stock. Run Setup first.');
        if (stockRow.available_quantity < qty) {
            throw new Error(`Insufficient stock (available: ${stockRow.available_quantity}, requested: ${qty})`);
        }

        // Get product + customer
        const [[product]] = await db.query(
            'SELECT price FROM product WHERE product_id=?',
            [product_id]
        );

        const [[customer]] = await db.query(
            'SELECT discount_percent FROM wholesale_customer WHERE wholesale_id=?',
            [wholesale_id]
        );

        const price = parseFloat(product.price);
        const disc_pct = parseFloat(customer.discount_percent);

        const subtotal = price * qty;
        const disc_amt = +(subtotal * disc_pct / 100).toFixed(2);
        const after_disc = +(subtotal - disc_amt).toFixed(2);
        const gst = +(after_disc * 0.18).toFixed(2);
        const total = +(after_disc + gst).toFixed(2);

        // Insert sale
        const [sale] = await db.query(
            `INSERT INTO offline_sales 
            (wholesale_id, product_id, quantity, sale_date, payment_method)
            VALUES (?, ?, ?, ?, ?)`,
            [wholesale_id, product_id, qty, sale_date, payment_method]
        );

        // Insert bill
        await db.query(
            'INSERT INTO wholesale_bill (offline_sale_id, discount, gst, total_amount) VALUES (?, ?, ?, ?)',
            [sale.insertId, disc_amt, gst, total]
        );

        // Update stock
        await db.query(
            'UPDATE stock SET available_quantity = available_quantity - ? WHERE product_id=?',
            [qty, product_id]
        );

        await db.commit();
        res.json({ message: 'Offline sale successful', total });

    } catch (e) {
        await db.rollback();
        res.status(400).json({ error: e.message });
    } finally {
        await db.end();
    }
});

// ============================================================
//  DELETE ONLINE SALE (also removes retail_bill, restores stock)
// ============================================================
app.delete('/api/online-sales/:id', async (req, res) => {
    const db = await getDB();
    try {
        await db.beginTransaction();

        // Get sale details so we can restore stock
        const [[sale]] = await db.query(
            'SELECT product_id, quantity FROM online_sales WHERE online_sale_id = ?',
            [req.params.id]
        );
        if (!sale) {
            await db.rollback();
            return res.status(404).json({ error: 'Sale not found' });
        }

        // Delete the retail bill first (FK constraint)
        await db.query('DELETE FROM retail_bill WHERE online_sale_id = ?', [req.params.id]);

        // Delete the sale
        await db.query('DELETE FROM online_sales WHERE online_sale_id = ?', [req.params.id]);

        // Restore stock
        await db.query(
            'UPDATE stock SET available_quantity = available_quantity + ? WHERE product_id = ?',
            [sale.quantity, sale.product_id]
        );

        await db.commit();
        res.json({ message: 'Online sale and bill deleted, stock restored' });
    } catch (e) {
        await db.rollback();
        res.status(400).json({ error: e.message });
    } finally {
        await db.end();
    }
});

// ============================================================
//  DELETE OFFLINE SALE (also removes wholesale_bill, restores stock)
// ============================================================
app.delete('/api/offline-sales/:id', async (req, res) => {
    const db = await getDB();
    try {
        await db.beginTransaction();

        // Get sale details so we can restore stock
        const [[sale]] = await db.query(
            'SELECT product_id, quantity FROM offline_sales WHERE offline_sale_id = ?',
            [req.params.id]
        );
        if (!sale) {
            await db.rollback();
            return res.status(404).json({ error: 'Sale not found' });
        }

        // Delete the wholesale bill first (FK constraint)
        await db.query('DELETE FROM wholesale_bill WHERE offline_sale_id = ?', [req.params.id]);

        // Delete the sale
        await db.query('DELETE FROM offline_sales WHERE offline_sale_id = ?', [req.params.id]);

        // Restore stock
        await db.query(
            'UPDATE stock SET available_quantity = available_quantity + ? WHERE product_id = ?',
            [sale.quantity, sale.product_id]
        );

        await db.commit();
        res.json({ message: 'Offline sale and bill deleted, stock restored' });
    } catch (e) {
        await db.rollback();
        res.status(400).json({ error: e.message });
    } finally {
        await db.end();
    }
});

// ============================================================
//  USER LOGIN — Customer Portal Authentication
//  POST /api/user/login
//  Body: { phone, name }
//  - If phone exists → return existing customer
//  - If phone not found → return needs_profile:true (no auto-create)
//    so the frontend can collect email + address first
// ============================================================
app.post('/api/user/login', async (req, res) => {
    const { phone, name } = req.body;
    if (!phone || !name)
        return res.status(400).json({ error: 'phone and name are required' });

    const phoneTrimmed = phone.trim();
    const nameTrimmed = name.trim();

    const db = await getDB();
    try {
        const [rows] = await db.query(
            'SELECT * FROM retail_customer WHERE phone = ?',
            [phoneTrimmed]
        );

        if (rows.length > 0) {
            // Existing customer — return their record
            const customer = rows[0];
            await db.end();
            return res.json({
                customer,
                is_new: false,
                message: 'Welcome back, ' + customer.name + '!'
            });
        }

        // New customer — don't create yet, ask frontend to collect email+address
        await db.end();
        return res.json({
            is_new: true,
            needs_profile: true,
            name: nameTrimmed,
            phone: phoneTrimmed,
            message: 'Please complete your profile to create an account.'
        });

    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ============================================================
//  USER REGISTER — Complete new customer profile
//  POST /api/user/register
//  Body: { phone, name, email, address }
//  Creates the retail_customer record with all required fields.
// ============================================================
app.post('/api/user/register', async (req, res) => {
    const { phone, name, email, address } = req.body;

    if (!phone || !name || !email || !address)
        return res.status(400).json({ error: 'phone, name, email and address are all required' });

    const phoneTrimmed = phone.trim();
    const nameTrimmed = name.trim();
    const emailTrimmed = email.trim();
    const addressTrimmed = address.trim();

    if (!emailTrimmed.includes('@'))
        return res.status(400).json({ error: 'Please enter a valid email address' });

    const db = await getDB();
    try {
        // Guard: phone might have been registered in the meantime
        const [existing] = await db.query(
            'SELECT retail_id FROM retail_customer WHERE phone = ?',
            [phoneTrimmed]
        );
        if (existing.length > 0) {
            const [[customer]] = await db.query(
                'SELECT * FROM retail_customer WHERE retail_id = ?',
                [existing[0].retail_id]
            );
            await db.end();
            return res.json({ customer, is_new: false, message: 'Account already exists. Logging you in.' });
        }

        const [result] = await db.query(
            'INSERT INTO retail_customer (name, phone, email, address) VALUES (?, ?, ?, ?)',
            [nameTrimmed, phoneTrimmed, emailTrimmed, addressTrimmed]
        );

        const [[newCustomer]] = await db.query(
            'SELECT * FROM retail_customer WHERE retail_id = ?',
            [result.insertId]
        );

        await db.end();
        return res.json({
            customer: newCustomer,
            is_new: true,
            message: 'Account created successfully! Welcome, ' + nameTrimmed + '!'
        });

    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ============================================================
//  ADMIN LOGIN
//  POST /api/admin/login
//  Body: { username, password }
//  Configure ADMIN_USER and ADMIN_PASS in .env (see .env.example).
// ============================================================
app.post('/api/admin/login', (req, res) => {
    const { username, password } = req.body;
    const ADMIN_USER = process.env.ADMIN_USER;
    const ADMIN_PASS = process.env.ADMIN_PASS;

    if (!ADMIN_USER || !ADMIN_PASS) {
        return res.status(500).json({ error: 'Admin credentials are not configured on the server.' });
    }

    if (username === ADMIN_USER && password === ADMIN_PASS) {
        return res.json({ success: true, message: 'Login successful' });
    }
    return res.status(401).json({ error: 'Incorrect username or password. Please try again.' });
});

// ============================================================
//  DASHBOARD STATS — ✅ FIXED: low_stock includes qty = 0
// ============================================================
app.get('/api/dashboard', async (req, res) => {
    const db = await getDB();
    // top=month → filter to current month; anything else → all time
    // top=all → all time | top=month → current month | top=pick → specific month/year
    const topMode = req.query.top || 'all';
    const topMonth = parseInt(req.query.month) || new Date().getMonth() + 1;
    const topYear = parseInt(req.query.year) || new Date().getFullYear();
    try {
        const [[{ total_suppliers }]] = await db.query('SELECT COUNT(*) AS total_suppliers FROM supplier');
        const [[{ total_products }]] = await db.query('SELECT COUNT(*) AS total_products FROM product');
        const [[{ total_retail }]] = await db.query('SELECT COUNT(*) AS total_retail FROM retail_customer');
        const [[{ total_wholesale }]] = await db.query('SELECT COUNT(*) AS total_wholesale FROM wholesale_customer');
        const [[{ online_sales }]] = await db.query('SELECT COUNT(*) AS online_sales FROM online_sales');
        const [[{ offline_sales }]] = await db.query('SELECT COUNT(*) AS offline_sales FROM offline_sales');
        const [[{ retail_revenue }]] = await db.query('SELECT COALESCE(SUM(total_amount),0) AS retail_revenue FROM retail_bill');
        const [[{ wholesale_revenue }]] = await db.query('SELECT COALESCE(SUM(total_amount),0) AS wholesale_revenue FROM wholesale_bill');

        const [[{ low_stock }]] = await db.query(
            'SELECT COUNT(*) AS low_stock FROM stock WHERE available_quantity <= 5'
        );

        const [[{ out_of_stock }]] = await db.query(
            'SELECT COUNT(*) AS out_of_stock FROM stock WHERE available_quantity = 0'
        );

        let topWhereClause = '';
        let topQueryParams = [];
        if (topMode === 'month') {
            topWhereClause = 'WHERE MONTH(os.sale_date) = MONTH(CURDATE()) AND YEAR(os.sale_date) = YEAR(CURDATE())';
        } else if (topMode === 'pick') {
            topWhereClause = 'WHERE MONTH(os.sale_date) = ? AND YEAR(os.sale_date) = ?';
            topQueryParams = [topMonth, topYear];
        }

        const [top_products] = await db.query(`
            SELECT p.product_name, SUM(os.quantity) AS units_sold
            FROM online_sales os
            JOIN product p ON p.product_id = os.product_id
            ${topWhereClause}
            GROUP BY p.product_id
            ORDER BY units_sold DESC
            LIMIT 5
        `, topQueryParams);

        const [recent_purchases] = await db.query(`
            SELECT pu.purchase_date, s.name AS supplier_name,
                   p.product_name, pu.quantity, p.price
            FROM purchase pu
            JOIN supplier s ON s.supplier_id = pu.supplier_id
            JOIN product  p ON p.product_id  = pu.product_id
            ORDER BY pu.purchase_id DESC
            LIMIT 5
        `);

        await db.end();
        res.json({
            total_suppliers, total_products, total_retail, total_wholesale,
            online_sales, offline_sales, retail_revenue, wholesale_revenue,
            low_stock, out_of_stock, top_products, recent_purchases
        });
    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ============================================================
//  MONTHLY SALES REPORT
// ============================================================
app.get('/api/monthly-sales', async (req, res) => {
    const { year, month } = req.query;
    if (!year || !month) return res.status(400).json({ error: 'year and month are required' });

    const db = await getDB();
    try {
        const [online] = await db.query(`
            SELECT
                p.product_id,
                p.product_name,
                p.brand,
                p.category,
                p.price                         AS unit_price,
                SUM(os.quantity)                AS units_sold,
                SUM(rb.total_amount)            AS revenue,
                SUM(rb.gst)                     AS total_gst,
                'Online'                        AS channel
            FROM online_sales os
            JOIN product      p  ON p.product_id      = os.product_id
            JOIN retail_bill  rb ON rb.online_sale_id  = os.online_sale_id
            WHERE YEAR(os.sale_date)  = ? AND MONTH(os.sale_date) = ?
            GROUP BY p.product_id
        `, [year, month]);

        const [offline] = await db.query(`
            SELECT
                p.product_id,
                p.product_name,
                p.brand,
                p.category,
                p.price                         AS unit_price,
                SUM(ofs.quantity)               AS units_sold,
                SUM(wb.total_amount)            AS revenue,
                SUM(wb.gst)                     AS total_gst,
                'Offline'                       AS channel
            FROM offline_sales ofs
            JOIN product        p  ON p.product_id       = ofs.product_id
            JOIN wholesale_bill wb ON wb.offline_sale_id  = ofs.offline_sale_id
            WHERE YEAR(ofs.sale_date)  = ? AND MONTH(ofs.sale_date) = ?
            GROUP BY p.product_id
        `, [year, month]);

        const [costs] = await db.query(`
            SELECT pu.product_id,
                   -- BUG FIX: previously used AVG(product.price) which is the
                   -- SELLING price, making profit always near-zero or negative.
                   -- The purchase table has no purchase_price column, so we
                   -- estimate cost as 70% of the product's current selling price —
                   -- a realistic wholesale/retail margin assumption.
                   AVG(p2.price) * 0.70 AS avg_purchase_price
            FROM purchase pu
            JOIN product  p2 ON p2.product_id = pu.product_id
            GROUP BY pu.product_id
        `);
        const costMap = {};
        costs.forEach(c => { costMap[c.product_id] = parseFloat(c.avg_purchase_price || 0); });

        const map = {};
        const addRow = (r) => {
            const id = r.product_id;
            if (!map[id]) {
                map[id] = {
                    product_id: id,
                    product_name: r.product_name,
                    brand: r.brand,
                    category: r.category,
                    unit_price: parseFloat(r.unit_price),
                    units_sold: 0,
                    online_units: 0,
                    offline_units: 0,
                    revenue: 0,
                    total_gst: 0,
                    cost: 0
                };
            }
            const units = parseInt(r.units_sold);
            const rev = parseFloat(r.revenue);
            const gst = parseFloat(r.total_gst);
            const avgCost = costMap[id] || parseFloat(r.unit_price) * 0.70;

            map[id].units_sold += units;
            map[id].revenue += rev;
            map[id].total_gst += gst;
            map[id].cost += avgCost * units;
            if (r.channel === 'Online') map[id].online_units += units;
            if (r.channel === 'Offline') map[id].offline_units += units;
        };
        online.forEach(addRow);
        offline.forEach(addRow);

        const products = Object.values(map).map(r => ({
            ...r,
            revenue: +r.revenue.toFixed(2),
            total_gst: +r.total_gst.toFixed(2),
            cost: +r.cost.toFixed(2),
            profit: +(r.revenue - r.cost).toFixed(2),
            margin_pct: r.revenue > 0
                ? +((r.revenue - r.cost) / r.revenue * 100).toFixed(1)
                : 0
        })).sort((a, b) => b.profit - a.profit);

        const totals = products.reduce((acc, r) => {
            acc.units_sold += r.units_sold;
            acc.revenue += r.revenue;
            acc.total_gst += r.total_gst;
            acc.cost += r.cost;
            acc.profit += r.profit;
            return acc;
        }, { units_sold: 0, revenue: 0, total_gst: 0, cost: 0, profit: 0 });
        totals.revenue = +totals.revenue.toFixed(2);
        totals.total_gst = +totals.total_gst.toFixed(2);
        totals.cost = +totals.cost.toFixed(2);
        totals.profit = +totals.profit.toFixed(2);
        totals.margin_pct = totals.revenue > 0
            ? +((totals.profit / totals.revenue) * 100).toFixed(1) : 0;

        await db.end();
        res.json({ year: +year, month: +month, products, totals });
    } catch (e) {
        await db.end();
        res.status(500).json({ error: e.message });
    }
});

// ─── START ────────────────────────────────────────────────────
app.listen(PORT, () => {
    console.log(`✅ Server running on http://localhost:${PORT}`);
    console.log(`   Admin panel  →  http://localhost:${PORT}/`);
    console.log(`   Customer portal →  http://localhost:${PORT}/user`);
});