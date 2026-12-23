from app.main import app, order_total


def test_no_discount_for_small_orders():
    assert order_total(100, 2) == 200


def test_discount_starts_at_ten_items():
    assert order_total(100, 10) == 900


def test_health_endpoint():
    response = app.test_client().get("/health")
    assert response.status_code == 200
    assert response.get_json()["status"] == "ok"
