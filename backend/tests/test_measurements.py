from datetime import UTC, datetime, timedelta

from .conftest import API, DANGEROUS, HEALTHY


def test_create_measurement_returns_explained_prediction(client, auth_headers):
    r = client.post(f"{API}/measurements", json=HEALTHY, headers=auth_headers)
    assert r.status_code == 201, r.text
    body = r.json()
    pred = body["prediction"]
    probs = pred["probabilities"]
    assert abs(probs["low"] + probs["mid"] + probs["high"] - 1) < 1e-4
    assert pred["risk_level"] in {"low", "mid", "high"}
    assert pred["model"]["name"] == "ann"
    assert {c["feature"] for c in pred["explanation"]} == {
        "age",
        "systolic_bp",
        "diastolic_bp",
        "blood_sugar",
        "body_temp",
        "heart_rate",
    }
    assert body["age_at_measurement"] == 28


def test_healthy_vitals_are_low_risk_and_dangerous_are_high(client, auth_headers):
    low = client.post(f"{API}/measurements", json=HEALTHY, headers=auth_headers).json()
    high = client.post(f"{API}/measurements", json=DANGEROUS, headers=auth_headers).json()
    assert low["prediction"]["risk_level"] == "low"
    assert high["prediction"]["risk_level"] == "high"
    codes = {a["code"] for a in high["prediction"]["alerts"]}
    assert {"severe_hypertension", "fever", "high_blood_sugar"} <= codes


def test_repeated_high_risk_alert(client, auth_headers):
    client.post(f"{API}/measurements", json=DANGEROUS, headers=auth_headers)
    r = client.post(f"{API}/measurements", json=DANGEROUS, headers=auth_headers).json()
    assert "repeated_high_risk" in {a["code"] for a in r["prediction"]["alerts"]}


def test_unit_conversion_mgdl_and_fahrenheit(client, auth_headers):
    payload = {
        **HEALTHY,
        "blood_sugar": 117,
        "blood_sugar_unit": "mg/dL",
        "body_temp": 98.6,
        "body_temp_unit": "F",
    }
    body = client.post(f"{API}/measurements", json=payload, headers=auth_headers).json()
    assert body["blood_sugar_mmol"] == 6.5
    assert body["body_temp_c"] == 37.0


def test_invalid_vitals_rejected(client, auth_headers):
    for bad in [
        {**HEALTHY, "systolic_bp": 300},
        {**HEALTHY, "diastolic_bp": 120, "systolic_bp": 110},
        {**HEALTHY, "body_temp": 45},
        {**HEALTHY, "measured_at": (datetime.now(UTC) + timedelta(days=1)).isoformat()},
    ]:
        assert client.post(f"{API}/measurements", json=bad, headers=auth_headers).status_code == 422


def test_history_pagination_get_and_delete(client, auth_headers):
    now = datetime.now(UTC)
    for d in range(3):
        client.post(
            f"{API}/measurements",
            json={**HEALTHY, "measured_at": (now - timedelta(days=d)).isoformat()},
            headers=auth_headers,
        )
    page = client.get(f"{API}/measurements?limit=2", headers=auth_headers).json()
    assert page["total"] == 3 and len(page["items"]) == 2
    first, second = page["items"]
    assert first["measured_at"] > second["measured_at"]

    mid = first["id"]
    assert client.get(f"{API}/measurements/{mid}", headers=auth_headers).status_code == 200
    assert client.delete(f"{API}/measurements/{mid}", headers=auth_headers).status_code == 204
    assert client.get(f"{API}/measurements/{mid}", headers=auth_headers).status_code == 404


def test_users_cannot_see_each_other(client, auth_headers):
    from .conftest import user_payload

    m = client.post(f"{API}/measurements", json=HEALTHY, headers=auth_headers).json()
    client.post(f"{API}/auth/register", json=user_payload(email="other@example.com"))
    tok = client.post(
        f"{API}/auth/login", json={"email": "other@example.com", "password": "s3cure-pass"}
    ).json()
    other = {"Authorization": f"Bearer {tok['access_token']}"}
    assert client.get(f"{API}/measurements/{m['id']}", headers=other).status_code == 404
    assert client.get(f"{API}/measurements", headers=other).json()["total"] == 0


def test_stats(client, auth_headers):
    client.post(f"{API}/measurements", json=HEALTHY, headers=auth_headers)
    client.post(f"{API}/measurements", json=DANGEROUS, headers=auth_headers)
    s = client.get(f"{API}/measurements/stats?days=7", headers=auth_headers).json()
    assert s["count"] == 2
    assert s["by_risk"]["high"] == 1
    assert s["latest_risk"] == "high"


def test_csv_import(client, auth_headers):
    csv = (
        "systolic_bp,diastolic_bp,blood_sugar,body_temp,heart_rate\n110,70,6.5,36.8,72\n999,70,6.5,36.8,72\n"
    )
    r = client.post(
        f"{API}/measurements/import",
        headers=auth_headers,
        files={"file": ("vitals.csv", csv.encode(), "text/csv")},
    )
    assert r.status_code == 200
    assert r.json()["imported"] == 1
    assert r.json()["errors"][0].startswith("row 3")


def test_import_rejects_bad_columns(client, auth_headers):
    r = client.post(
        f"{API}/measurements/import",
        headers=auth_headers,
        files={"file": ("v.csv", b"a,b\n1,2\n", "text/csv")},
    )
    assert r.status_code == 400
