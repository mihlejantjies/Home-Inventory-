

-- 1. TABLE SETUP
DROP TABLE IF EXISTS warranties;   -- must go first if warranty_table.sql was run before
DROP TABLE IF EXISTS items;

CREATE TABLE items (
    item_id        INT IDENTITY(1,1) PRIMARY KEY,
    item_name      VARCHAR(100)  NOT NULL,
    category       VARCHAR(30)   NOT NULL,
    [condition]    VARCHAR(10)   NOT NULL DEFAULT 'good'
                   CHECK ([condition] IN ('new', 'good', 'worn', 'damaged')),
    location       VARCHAR(50)   NOT NULL,
    purchase_price DECIMAL(10,2) NULL CHECK (purchase_price >= 0)
);

-- 2. SAMPLE DATA (includes items to remove and a mistake on purpose)
INSERT INTO items (item_name, category, [condition], location, purchase_price) VALUES
('Laptop',           'Electronics', 'good',    'Desk',      12999.00),
('Headphones',       'Electronics', 'good',    'Bedroom',    1899.00),
('Phone charger',    'Electronics', 'worn',    'Desk',        299.00),
('Old monitor',      'Electronics', 'worn',    'Storage',    2500.00),   -- to be sold
('Winter jacket',    'Clothes',     'good',    'Wardrobe',   1200.00),
('Sneakers',         'Clothes',     'good',    'Wardrobe',   1499.00),
('Old hoodie',       'Clothes',     'worn',    'Wardrobe',    450.00),   -- to be donated
('Clean Code',       'Books',       'good',    'Bookshelf',   650.00),
('Kettle',           'Household',   'good',    'Kitchen',     399.00),
('Desk lamp',        'Household',   'good',    'Desk',        250.00),
('Broken toaster',   'Household',   'damaged', 'Kitchen',     350.00),   -- to be thrown away
('TEST ITEM',        'Test',        'new',     'Nowhere',       1.00);   -- added by mistake

SELECT * FROM items ORDER BY item_id;

-- 3. UPDATE: preview with SELECT first, then change

-- 3a. Update an item's condition (good -> worn)
SELECT * FROM items WHERE item_name = 'Sneakers';
UPDATE items SET [condition] = 'worn' WHERE item_name = 'Sneakers';

-- 3b. Move things to storage
UPDATE items SET location = 'Storage' WHERE item_name = 'Winter jacket';

-- 3c. Add the warranty_until column, then fill it in
ALTER TABLE items ADD warranty_until DATE NULL;
GO

UPDATE items SET warranty_until = '2027-06-30' WHERE item_name = 'Laptop';
UPDATE items SET warranty_until = '2027-12-31' WHERE item_name = 'Headphones';
UPDATE items SET warranty_until = '2025-03-01' WHERE item_name = 'Kettle';

-- 4. DELETE: use a transaction so you can undo mistakes

-- 4a. Remove items that were sold, donated or thrown away
SELECT * FROM items WHERE item_name IN ('Old monitor', 'Old hoodie', 'Broken toaster');

BEGIN TRANSACTION;
DELETE FROM items WHERE item_name IN ('Old monitor', 'Old hoodie', 'Broken toaster');
COMMIT;      -- expected: 3 rows (use ROLLBACK if the count looks wrong)

-- 4b. Remove the entry added by mistake
SELECT * FROM items WHERE category = 'Test';

BEGIN TRANSACTION;
DELETE FROM items WHERE category = 'Test';
COMMIT;      -- expected: 1 row

-- 5. REPORTS

-- Items and value by category
SELECT category, COUNT(*) AS items, SUM(purchase_price) AS total_value
FROM items
GROUP BY category
ORDER BY total_value DESC;

-- What is where
SELECT location, COUNT(*) AS items
FROM items
GROUP BY location
ORDER BY items DESC;

-- Items that need attention
SELECT item_name, [condition], location FROM items WHERE [condition] IN ('worn', 'damaged');

-- Warranty status
SELECT item_name, warranty_until,
       CASE WHEN warranty_until >= CAST(GETDATE() AS DATE) THEN 'Covered' ELSE 'Expired' END AS warranty_status
FROM items
WHERE warranty_until IS NOT NULL
ORDER BY warranty_until;