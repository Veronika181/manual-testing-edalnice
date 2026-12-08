-- Test data for the model database. All data is fictional.
-- The data deliberately contains data-quality defects; finding them is the job of checks.sql.
-- Prices of the vignette types match the real price list shown on edalnice.gov.cz on 8 December 2026.

INSERT INTO vignette_type (id, name, days, price_czk) VALUES
    (1, '1 rok',  365, 2570),
    (2, '30 dní',  30,  480),
    (3, '10 dní',  10,  300),
    (4, '1 den',    1,  230);

INSERT INTO vehicle (id, country, licence_plate) VALUES
    (1, 'CZ', '1P35010'),
    (2, 'CZ', '2AB4567'),
    (3, 'SK', 'BA123XY'),
    (4, 'CZ', '3c1 2345'),
    (5, 'CZ', '2AB4567'),
    (6, 'DE', 'M-XY-123'),
    (7, 'PL', 'WX12345'),
    (8, 'CZ', '5T81234');

INSERT INTO customer (id, email) VALUES
    (1, 'anna@example.com'),
    (2, 'petr@example.com'),
    (3, NULL),
    (4, 'jan.example.com'),
    (5, 'eva@example.com');

INSERT INTO vignette_order (id, customer_id, vehicle_id, type_id, valid_from, valid_to, price_paid_czk, status) VALUES
    ( 1, 1,  1, 1, '2026-01-01', '2026-12-31', 2570, 'PAID'),
    ( 2, 2,  2, 2, '2026-03-01', '2026-03-30',  480, 'PAID'),
    ( 3, 1,  3, 3, '2026-07-10', '2026-07-19',  300, 'PAID'),
    ( 4, 5,  7, 4, '2026-08-15', '2026-08-15',  230, 'PAID'),
    ( 5, 2,  8, 3, '2026-05-01', '2026-05-11',  300, 'PAID'),
    ( 6, 5,  1, 2, '2026-06-01', '2026-06-30',  420, 'PAID'),
    ( 7, 1,  2, 4, '2026-09-09', '2026-09-09',  230, 'PAID'),
    ( 8, 3,  3, 2, '2026-10-01', '2026-10-30',  480, 'NEW'),
    ( 9, 4,  7, 1, '2026-02-01', '2027-01-31', 2570, 'PAID'),
    (10, 2, 99, 4, '2026-04-04', '2026-04-04',  230, 'CANCELLED'),
    (11, 5,  7, 2, '2026-08-01', '2026-08-30',  480, 'PAID');

INSERT INTO payment (id, order_id, amount_czk, status) VALUES
    ( 1,  1, 2570, 'OK'),
    ( 2,  2,  480, 'OK'),
    ( 3,  3,  300, 'OK'),
    ( 4,  4,  230, 'OK'),
    ( 5,  5,  300, 'OK'),
    ( 6,  6,  420, 'OK'),
    ( 7,  7,  230, 'FAILED'),
    ( 8,  9, 2750, 'OK'),
    ( 9, 42,  300, 'OK'),
    (10, 11,  480, 'OK'),
    (11,  2,  480, 'OK');
