-- Model database of a motorway vignette e-shop (simplified, for SQL testing practice).
-- Not the real eDálnice database: tables, columns and data are made up.
-- Runs on SQLite; the queries use standard SQL that also runs on MySQL/PostgreSQL
-- except where noted.

CREATE TABLE vignette_type (
    id          INTEGER PRIMARY KEY,
    name        TEXT    NOT NULL,
    days        INTEGER NOT NULL,          -- length of validity
    price_czk   INTEGER NOT NULL           -- full price in CZK
);

CREATE TABLE vehicle (
    id              INTEGER PRIMARY KEY,
    country         TEXT NOT NULL,         -- ISO code of the registration country
    licence_plate   TEXT NOT NULL          -- rule: uppercase letters and digits only, 1–10 chars
);

CREATE TABLE customer (
    id      INTEGER PRIMARY KEY,
    email   TEXT                           -- rule: required, must contain '@'
);

CREATE TABLE vignette_order (
    id              INTEGER PRIMARY KEY,
    customer_id     INTEGER NOT NULL REFERENCES customer(id),
    vehicle_id      INTEGER NOT NULL REFERENCES vehicle(id),
    type_id         INTEGER NOT NULL REFERENCES vignette_type(id),
    valid_from      TEXT    NOT NULL,      -- ISO date
    valid_to        TEXT    NOT NULL,      -- rule: valid_from + days - 1
    price_paid_czk  INTEGER NOT NULL,      -- rule: equals vignette_type.price_czk
    status          TEXT    NOT NULL       -- NEW, PAID, CANCELLED
);

CREATE TABLE payment (
    id          INTEGER PRIMARY KEY,
    order_id    INTEGER NOT NULL,          -- intentionally no FK, so orphans can be detected
    amount_czk  INTEGER NOT NULL,
    status      TEXT    NOT NULL           -- OK, FAILED
);
