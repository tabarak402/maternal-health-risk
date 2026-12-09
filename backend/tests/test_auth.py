from .conftest import API, user_payload


def test_register_returns_profile_without_password(client):
    r = client.post(f"{API}/auth/register", json=user_payload())
    assert r.status_code == 201
    body = r.json()
    assert body["email"] == "ayse@example.com"
    assert body["age"] == 28
    assert body["pregnancy_week"] == 20
    assert "password" not in body and "password_hash" not in body


def test_register_duplicate_email_conflicts(client):
    client.post(f"{API}/auth/register", json=user_payload())
    r = client.post(f"{API}/auth/register", json=user_payload(email="AYSE@example.com"))
    assert r.status_code == 409


def test_register_validates_input(client):
    r = client.post(f"{API}/auth/register", json=user_payload(password="short"))
    assert r.status_code == 422
    r = client.post(f"{API}/auth/register", json=user_payload(birth_date="2024-01-01"))
    assert r.status_code == 422


def test_login_wrong_password(client):
    client.post(f"{API}/auth/register", json=user_payload())
    r = client.post(f"{API}/auth/login", json={"email": "ayse@example.com", "password": "nope"})
    assert r.status_code == 401


def test_oauth2_token_form(client):
    client.post(f"{API}/auth/register", json=user_payload())
    r = client.post(f"{API}/auth/token", data={"username": "ayse@example.com", "password": "s3cure-pass"})
    assert r.status_code == 200 and r.json()["token_type"] == "bearer"


def test_protected_routes_require_token(client):
    assert client.get(f"{API}/users/me").status_code == 401
    assert client.get(f"{API}/measurements").status_code == 401
    bad = {"Authorization": "Bearer not-a-token"}
    assert client.get(f"{API}/users/me", headers=bad).status_code == 401


def test_update_profile(client, auth_headers):
    r = client.put(f"{API}/users/me", json={"full_name": "Ayşe Demir"}, headers=auth_headers)
    assert r.status_code == 200
    assert r.json()["full_name"] == "Ayşe Demir"
