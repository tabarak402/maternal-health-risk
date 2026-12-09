from .conftest import API, DANGEROUS, HEALTHY


def test_health(client):
    r = client.get(f"{API}/health")
    assert r.json() == {"status": "ok", "active_model": "ann"}


def test_models_endpoint_lists_all_trained_models(client):
    models = client.get(f"{API}/models").json()
    assert {m["name"] for m in models} == {"ann", "logreg", "random_forest", "xgboost"}
    active = [m for m in models if m["is_active"]]
    assert len(active) == 1 and active[0]["name"] == "ann"
    assert "f1_macro" in active[0]["test_metrics"]


def test_anonymous_predict(client):
    r = client.post(f"{API}/predict", json={**DANGEROUS, "age": 35})
    assert r.status_code == 200
    assert r.json()["risk_level"] == "high"


def test_pdf_report_in_both_languages(client, auth_headers):
    client.post(f"{API}/measurements", json=HEALTHY, headers=auth_headers)
    for lang in ("en", "tr"):
        r = client.get(f"{API}/reports/pdf?days=30&lang={lang}", headers=auth_headers)
        assert r.status_code == 200
        assert r.headers["content-type"] == "application/pdf"
        assert r.content.startswith(b"%PDF")


def test_pdf_report_without_measurements(client, auth_headers):
    r = client.get(f"{API}/reports/pdf", headers=auth_headers)
    assert r.status_code == 200
