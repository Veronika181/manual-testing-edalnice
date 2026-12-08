"""Runs every data-quality check from sql/checks.sql against the model database.

The seed data contains known defects. Each test asserts that its check finds exactly
those defects: no more (false alarms) and no fewer (missed defects).
"""
import re
import sqlite3
from pathlib import Path

import pytest

SQL_DIR = Path(__file__).resolve().parent.parent / "sql"


def load_checks():
    text = (SQL_DIR / "checks.sql").read_text(encoding="utf-8")
    parts = re.split(r"^-- name: (\w+)\s*$", text, flags=re.MULTILINE)
    return {name: sql.strip() for name, sql in zip(parts[1::2], parts[2::2])}


CHECKS = load_checks()


@pytest.fixture
def db():
    conn = sqlite3.connect(":memory:")
    conn.executescript((SQL_DIR / "schema.sql").read_text(encoding="utf-8"))
    conn.executescript((SQL_DIR / "seed.sql").read_text(encoding="utf-8"))
    yield conn
    conn.close()


def run(db, name):
    return db.execute(CHECKS[name]).fetchall()


def test_all_checks_are_covered():
    tested = {name for name in globals() if name.startswith("test_C")}
    expected = {f"test_{name}" for name in CHECKS}
    assert expected <= tested, f"checks without a test: {expected - tested}"


def test_C01_invalid_licence_plate(db):
    assert [row[0] for row in run(db, "C01_invalid_licence_plate")] == [4, 6]


def test_C02_duplicate_vehicle(db):
    rows = run(db, "C02_duplicate_vehicle")
    assert len(rows) == 1
    country, plate, occurrences, ids = rows[0]
    assert (country, plate, occurrences) == ("CZ", "2AB4567", 2)
    assert sorted(ids.split(",")) == ["2", "5"]


def test_C03_missing_or_invalid_email(db):
    assert run(db, "C03_missing_or_invalid_email") == [(3, None), (4, "jan.example.com")]


def test_C04_wrong_validity_end(db):
    rows = run(db, "C04_wrong_validity_end")
    assert [(r[0], r[3], r[4]) for r in rows] == [(5, "2026-05-11", "2026-05-10")]


def test_C05_price_differs_from_price_list(db):
    assert run(db, "C05_price_differs_from_price_list") == [(6, "30 dní", 480, 420)]


def test_C06_paid_order_without_successful_payment(db):
    assert run(db, "C06_paid_order_without_successful_payment") == [(7, "PAID")]


def test_C07_payment_amount_mismatch(db):
    assert run(db, "C07_payment_amount_mismatch") == [(8, 9, 2570, 2750)]


def test_C08_order_with_unknown_vehicle(db):
    assert run(db, "C08_order_with_unknown_vehicle") == [(10, 99)]


def test_C09_orphan_payment(db):
    assert run(db, "C09_orphan_payment") == [(9, 42, 300)]


def test_C10_order_paid_more_than_once(db):
    assert run(db, "C10_order_paid_more_than_once") == [(2, 2, 960)]


def test_C11_overlapping_vignettes(db):
    pairs = [(r[1], r[2]) for r in run(db, "C11_overlapping_vignettes")]
    # Vehicle 1: a 30-day vignette (6) bought while the yearly one (1) was valid.
    # Vehicle 7: a yearly vignette (9) plus a 1-day (4) and a 30-day (11) one in the same period.
    assert pairs == [(1, 6), (4, 9), (4, 11), (9, 11)]


def test_checks_pass_on_clean_data(db):
    """Fix every planted defect: all checks must then return no rows (no false alarms)."""
    db.executescript("""
        UPDATE vehicle SET licence_plate = '3C12345' WHERE id = 4;
        UPDATE vehicle SET licence_plate = 'MXY123'  WHERE id = 6;
        DELETE FROM vehicle WHERE id = 5;
        UPDATE customer SET email = 'novak@example.com' WHERE id = 3;
        UPDATE customer SET email = 'jan@example.com'   WHERE id = 4;
        UPDATE vignette_order SET valid_to = '2026-05-10' WHERE id = 5;
        UPDATE vignette_order SET price_paid_czk = 480 WHERE id = 6;
        UPDATE payment SET amount_czk = 480 WHERE id = 6;
        UPDATE payment SET status = 'OK' WHERE id = 7;
        UPDATE payment SET amount_czk = 2570 WHERE id = 8;
        UPDATE vignette_order SET vehicle_id = 8 WHERE id = 10;
        DELETE FROM payment WHERE id IN (9, 11);
        UPDATE vignette_order SET status = 'CANCELLED' WHERE id IN (4, 6, 11);
    """)
    for name, sql in CHECKS.items():
        assert db.execute(sql).fetchall() == [], name


def test_rollback_keeps_data_unchanged(db):
    """A failed price change inside a transaction is rolled back completely."""
    before = db.execute("SELECT id, price_czk FROM vignette_type ORDER BY id").fetchall()

    db.execute("BEGIN")
    db.execute("UPDATE vignette_type SET price_czk = price_czk * 2")
    assert db.execute("SELECT price_czk FROM vignette_type WHERE id = 1").fetchone() == (5140,)
    db.execute("ROLLBACK")

    assert db.execute("SELECT id, price_czk FROM vignette_type ORDER BY id").fetchall() == before
