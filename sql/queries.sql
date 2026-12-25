-- Check queries for a retail ERP.
-- They run on the fictional schema in schema.sql. All are read-only (SELECT).
-- Each query answers a common ticket question.
-- NCM is the Brazilian tax classification code for goods.

-- 1. "The item won't go through checkout" / "the invoice was rejected":
--    active products with incomplete records (no barcode, no NCM or no price).
SELECT id, description,
       CASE WHEN barcode IS NULL OR barcode = '' THEN 'no barcode' END AS barcode_issue,
       CASE WHEN ncm IS NULL OR ncm = '' THEN 'no NCM' END AS tax_issue,
       CASE WHEN sale_price IS NULL OR sale_price <= 0 THEN 'no price' END AS price_issue
FROM product
WHERE active = 1
  AND (barcode IS NULL OR barcode = ''
       OR ncm IS NULL OR ncm = ''
       OR sale_price IS NULL OR sale_price <= 0)
ORDER BY description;

-- 2. "I scan one product and another one shows up":
--    barcodes used by more than one active product.
SELECT barcode, COUNT(*) AS products, GROUP_CONCAT(description, ' | ') AS descriptions
FROM product
WHERE active = 1 AND barcode IS NOT NULL AND barcode <> ''
GROUP BY barcode
HAVING COUNT(*) > 1;

-- 3. "The stock in the system doesn't match the shelf":
--    products with negative stock (sold before the delivery was entered).
SELECT p.id, p.description, e.quantity
FROM stock e
JOIN product p ON p.id = e.product_id
WHERE e.quantity < 0
ORDER BY e.quantity;

-- 4. "The register doesn't balance at closing":
--    sales, not canceled, where the payments don't add up to the total.
SELECT v.id, v.register, v.sold_at, v.total,
       COALESCE(SUM(vp.amount), 0) AS paid,
       ROUND(v.total - COALESCE(SUM(vp.amount), 0), 2) AS difference
FROM sale v
LEFT JOIN sale_payment vp ON vp.sale_id = v.id
WHERE v.canceled = 0
GROUP BY v.id, v.register, v.sold_at, v.total
HAVING ROUND(v.total - COALESCE(SUM(vp.amount), 0), 2) <> 0
ORDER BY v.sold_at;

-- 5. Daily summary by register and payment method, to check against the closing report.
SELECT v.register, vp.method, COUNT(DISTINCT v.id) AS sales, ROUND(SUM(vp.amount), 2) AS total
FROM sale v
JOIN sale_payment vp ON vp.sale_id = v.id
WHERE v.canceled = 0 AND DATE(v.sold_at) = '2026-11-10'
GROUP BY v.register, vp.method
ORDER BY v.register, vp.method;
