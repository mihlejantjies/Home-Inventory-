# Home Inventory & Belongings Log

A SQL Server (T-SQL) practice project that keeps a structured record of electronics, clothes, books and household items. It practises `UPDATE`, `ALTER TABLE`, `DELETE` and a linked second table for warranties.

## Files

| File | Description |
|---|---|
| `home_inventory.sql` | Creates `items`, adds sample data, updates, alters, deletes and reports |
| `warranty_table.sql` | Creates a linked `warranties` table. Run it after `home_inventory.sql` |
| `README_home_inventory.md` | Project documentation |

## Requirements

- SQL Server 2016 or later (Express is fine)
- SQL Server Management Studio (SSMS), Visual Studio or another SQL client

## How to run

1. Create and select a database:
   ```sql
   CREATE DATABASE HomeInventory;
   GO
   USE HomeInventory;
   ```
2. Open `home_inventory.sql` in its own query window. Run it one section at a time.
3. Open `warranty_table.sql` in a **separate** query window, with the same database selected, and run it.

> **Order matters.** `warranty_table.sql` needs the `items` table and its `warranty_until` column to exist first.

> **Warning:** `home_inventory.sql` starts by dropping `warranties` and `items`. Running section 1 again deletes all their data.

> **Note:** keep the `GO` after the `ALTER TABLE` statement. SQL Server needs it before the new column can be used.

## Table: `items`

| Column | Type | Rules | Purpose |
|---|---|---|---|
| `item_id` | `INT` | Primary key, auto-numbered | Unique identifier |
| `item_name` | `VARCHAR(100)` | Required | Name of the item |
| `category` | `VARCHAR(30)` | Required | Electronics, Clothes, Books or Household |
| `condition` | `VARCHAR(10)` | `new`, `good`, `worn` or `damaged`. Defaults to `good` | State of the item. Written as `[condition]` in the script |
| `location` | `VARCHAR(50)` | Required | Where it is kept |
| `purchase_price` | `DECIMAL(10,2)` | Optional, 0 or more | Price paid, in rand |
| `warranty_until` | `DATE` | Optional. Added later with `ALTER TABLE` | Warranty expiry date |

## Table: `warranties`

| Column | Type | Rules | Purpose |
|---|---|---|---|
| `warranty_id` | `INT` | Primary key, auto-numbered | Unique identifier |
| `item_id` | `INT` | Required, links to `items.item_id`, `ON DELETE CASCADE` | Which item is covered |
| `warranty_until` | `DATE` | Required | Expiry date |
| `provider` | `VARCHAR(50)` | Optional | Manufacturer or retailer |

Deleting an item also deletes its warranty row.

## What `home_inventory.sql` does

| Section | Action | Rows affected |
|---|---|---|
| 1. Setup | Creates the table | - |
| 2. Sample data | Inserts entries, including items to remove and a test row | 12 |
| 3a. Update | Changes the sneakers from `good` to `worn` | 1 |
| 3b. Update | Moves the winter jacket to Storage | 1 |
| 3c. Alter + update | Adds `warranty_until`, then fills it for the laptop, headphones and kettle | 3 |
| 4a. Delete | Removes the sold monitor, donated hoodie and broken toaster | 3 |
| 4b. Delete | Removes the test row | 1 |
| 5. Reports | Value by category, items by location, items needing attention, warranty status | - |

## What `warranty_table.sql` does

| Step | Action | Rows affected |
|---|---|---|
| 1 | Creates `warranties` | - |
| 2 | Copies the existing warranty dates from `items`, then adds providers | 3 |
| 3 | Optional, commented out: drops `warranty_until` from `items` so dates live in one place | - |
| 4 | Report joining both tables with days left and covered or expired status | - |

## Expected results

After `home_inventory.sql` has run, 8 rows remain, worth R19,195.00 in total.

| Category | Items | Total value |
|---|---|---|
| Electronics | 3 | R15,197.00 |
| Clothes | 2 | R2,699.00 |
| Books | 1 | R650.00 |
| Household | 2 | R649.00 |

Items needing attention: Phone charger and Sneakers (both `worn`).

Warranty status depends on the date you run it. As of December 2026:

| Item | Warranty until | Status |
|---|---|---|
| Kettle | 2025-03-01 | Expired |
| Laptop | 2027-06-30 | Covered |
| Headphones | 2027-12-31 | Covered |

## Troubleshooting

- **"Invalid object name 'items'":** `warranty_table.sql` ran before `home_inventory.sql`, or the two are in different databases. Run them in the order above, with the same database selected.
- **Red underlines on `warranty_until` in the Error List:** the editor checks the file before the `ALTER TABLE` has run, so it doesn't know the column yet. These are not run errors. Run the script and check the Messages pane, then refresh IntelliSense with **Ctrl+Shift+R**.
- **"Could not drop object 'items'":** an older copy of `home_inventory.sql` was used. The current one drops `warranties` first.

## Safe editing habits

- Run a `SELECT` with the same `WHERE` clause before an `UPDATE` or `DELETE`.
- Never leave out `WHERE` unless you mean to change every row.
- For deletes, run `BEGIN TRANSACTION` and the `DELETE` first, check the row count, then run `COMMIT` or `ROLLBACK`.

## Testing

The query logic and expected results were checked in SQL Server 2025, with the table definitions adapted. The scripts have run and are executed well on SQL Server 2025.

## Possible improvements

- Add `date_acquired` and `serial_number` columns.
- Add a `status` column (owned, sold, donated, discarded) instead of deleting rows, to keep a history.
- Move categories and locations into their own tables to prevent typos.
