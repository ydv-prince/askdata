from fastapi.testclient import TestClient

from app.main import app


def test_return_rate_by_category_has_expected_shape():
    with TestClient(app) as client:
        response = client.get("/returns/by-category")

    assert response.status_code == 200
    rows = response.json()
    assert len(rows) > 0
    for row in rows:
        assert set(row) == {"category", "returned_items", "total_items", "return_rate_pct"}
        assert 0 <= row["return_rate_pct"] <= 100
        assert row["returned_items"] <= row["total_items"]


def test_return_rate_is_sorted_highest_first():
    with TestClient(app) as client:
        rows = client.get("/returns/by-category").json()

    rates = [row["return_rate_pct"] for row in rows]
    assert rates == sorted(rates, reverse=True)


def test_known_category_matches_sql_practice_result():
    # Verified in Phase 1: Jumpsuits & Rompers, 106 of 801 items returned
    with TestClient(app) as client:
        rows = client.get("/returns/by-category").json()

    jumpsuits = next(r for r in rows if r["category"] == "Jumpsuits & Rompers")
    assert jumpsuits["returned_items"] == 106
    assert jumpsuits["total_items"] == 801
    assert jumpsuits["return_rate_pct"] == 13.23