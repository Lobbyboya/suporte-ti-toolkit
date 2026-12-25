-- FICTIONAL retail ERP schema, created only to exercise the queries.
-- It does not reproduce the tables of any real system.

CREATE TABLE product (
  id            INTEGER PRIMARY KEY,
  description     TEXT    NOT NULL,
  barcode TEXT,
  ncm           TEXT,
  sale_price   REAL,
  active         INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE stock (
  product_id INTEGER PRIMARY KEY REFERENCES product (id),
  quantity REAL NOT NULL
);

CREATE TABLE sale (
  id        INTEGER PRIMARY KEY,
  register     INTEGER NOT NULL,
  sold_at TEXT    NOT NULL,
  total     REAL    NOT NULL,
  canceled INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE sale_payment (
  id       INTEGER PRIMARY KEY,
  sale_id INTEGER NOT NULL REFERENCES sale (id),
  method    TEXT    NOT NULL,
  amount    REAL    NOT NULL
);

-- Sample data, with problems planted for the queries to find.
INSERT INTO product (id, description, barcode, ncm, sale_price, active) VALUES
  (1, 'Rice 5kg',         '7890000000011', '10063021', 28.90, 1),
  (2, 'Beans 1kg',        '7890000000028', '07133319',  8.50, 1),
  (3, 'Coffee 500g',         '7890000000035', NULL,       18.90, 1),  -- no NCM
  (4, 'Sugar 1kg',        '7890000000042', '17019900',  0,    1),  -- zero price
  (5, 'Soybean oil 900ml','7890000000028', '15079011',  7.99, 1),  -- duplicate barcode
  (6, 'Pasta 500g',     '7890000000066', '19021900',  4.50, 1),
  (7, 'Old product',    NULL,            NULL,        NULL, 0);  -- inactive: must be ignored

INSERT INTO stock (product_id, quantity) VALUES
  (1, 40), (2, 12), (3, 6), (4, 25), (5, 18),
  (6, -3);  -- negative stock

INSERT INTO sale (id, register, sold_at, total, canceled) VALUES
  (101, 1, '2026-11-10 09:15:00', 37.40, 0),
  (102, 1, '2026-11-10 09:42:00', 18.90, 0),
  (103, 2, '2026-11-10 10:05:00', 12.49, 0),  -- no payment recorded
  (104, 2, '2026-11-10 10:30:00', 28.90, 0),  -- payment below the total
  (105, 1, '2026-11-10 11:00:00',  8.50, 1);  -- canceled: must be ignored

INSERT INTO sale_payment (sale_id, method, amount) VALUES
  (101, 'CASH', 37.40),
  (102, 'PIX',      18.90),
  (104, 'CARD',   20.00);
