-- Data-quality checks for the vignette e-shop model database.
-- Every check returns the rows that break a business rule: an empty result means the check passed.
-- Each check starts with a "-- name:" line so the pytest suite can run it on its own.
-- Written for SQLite; notes show the MySQL equivalent where the syntax differs.


-- name: C01_invalid_licence_plate
-- Rule: plate contains only uppercase letters and digits, 1–10 characters.
-- MySQL: WHERE licence_plate NOT REGEXP '^[A-Z0-9]{1,10}$'
SELECT id, country, licence_plate
FROM vehicle
WHERE licence_plate GLOB '*[^A-Z0-9]*'
   OR length(licence_plate) NOT BETWEEN 1 AND 10
ORDER BY id;


-- name: C02_duplicate_vehicle
-- Rule: a vehicle (country + plate) is stored only once.
SELECT country, licence_plate, COUNT(*) AS occurrences, GROUP_CONCAT(id) AS vehicle_ids
FROM vehicle
GROUP BY country, licence_plate
HAVING COUNT(*) > 1;


-- name: C03_missing_or_invalid_email
-- Rule: every customer has an e-mail address with an '@'.
SELECT id, email
FROM customer
WHERE email IS NULL
   OR TRIM(email) = ''
   OR email NOT LIKE '%_@_%'
ORDER BY id;


-- name: C04_wrong_validity_end
-- Rule: valid_to = valid_from + (days - 1) of the vignette type.
-- MySQL: DATE_ADD(o.valid_from, INTERVAL t.days - 1 DAY)
SELECT o.id AS order_id, t.name, o.valid_from, o.valid_to,
       date(o.valid_from, '+' || (t.days - 1) || ' days') AS expected_valid_to
FROM vignette_order o
JOIN vignette_type t ON t.id = o.type_id
WHERE o.valid_to <> date(o.valid_from, '+' || (t.days - 1) || ' days')
ORDER BY o.id;


-- name: C05_price_differs_from_price_list
-- Rule: the price paid equals the list price of the vignette type.
SELECT o.id AS order_id, t.name, t.price_czk AS list_price, o.price_paid_czk
FROM vignette_order o
JOIN vignette_type t ON t.id = o.type_id
WHERE o.price_paid_czk <> t.price_czk
ORDER BY o.id;


-- name: C06_paid_order_without_successful_payment
-- Rule: an order in status PAID has at least one payment with status OK.
SELECT o.id AS order_id, o.status
FROM vignette_order o
WHERE o.status = 'PAID'
  AND NOT EXISTS (
      SELECT 1 FROM payment p
      WHERE p.order_id = o.id AND p.status = 'OK'
  )
ORDER BY o.id;


-- name: C07_payment_amount_mismatch
-- Rule: a successful payment is for exactly the order price.
SELECT p.id AS payment_id, p.order_id, o.price_paid_czk AS order_price, p.amount_czk AS paid
FROM payment p
JOIN vignette_order o ON o.id = p.order_id
WHERE p.status = 'OK'
  AND p.amount_czk <> o.price_paid_czk
ORDER BY p.id;


-- name: C08_order_with_unknown_vehicle
-- Rule: every order references an existing vehicle (referential integrity).
SELECT o.id AS order_id, o.vehicle_id
FROM vignette_order o
LEFT JOIN vehicle v ON v.id = o.vehicle_id
WHERE v.id IS NULL
ORDER BY o.id;


-- name: C09_orphan_payment
-- Rule: every payment belongs to an existing order.
SELECT p.id AS payment_id, p.order_id, p.amount_czk
FROM payment p
LEFT JOIN vignette_order o ON o.id = p.order_id
WHERE o.id IS NULL
ORDER BY p.id;


-- name: C10_order_paid_more_than_once
-- Rule: an order has at most one successful payment (no double charge).
SELECT order_id, COUNT(*) AS successful_payments, SUM(amount_czk) AS total_paid
FROM payment
WHERE status = 'OK'
GROUP BY order_id
HAVING COUNT(*) > 1;


-- name: C11_overlapping_vignettes
-- Rule: a vehicle does not have two paid vignettes valid on the same day
-- (the customer would pay twice for the same period).
SELECT a.vehicle_id, a.id AS order_a, b.id AS order_b,
       a.valid_from AS a_from, a.valid_to AS a_to,
       b.valid_from AS b_from, b.valid_to AS b_to
FROM vignette_order a
JOIN vignette_order b
  ON a.vehicle_id = b.vehicle_id
 AND a.id < b.id
 AND a.valid_from <= b.valid_to
 AND b.valid_from <= a.valid_to
WHERE a.status = 'PAID' AND b.status = 'PAID'
ORDER BY a.vehicle_id, a.id;
