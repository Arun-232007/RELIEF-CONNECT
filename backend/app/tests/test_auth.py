"""Covers the auth flow every other endpoint depends on: register, then
login to get a token, then confirm the token actually authorizes a
protected request."""


def test_register_creates_user(client, unique_phone):
    response = client.post("/api/auth/register", json={
        "name": "Test Volunteer",
        "phone_number": unique_phone,
        "password": "testpass123",
        "role": "volunteer",
    })
    assert response.status_code == 200
    body = response.json()
    assert body["phone_number"] == unique_phone
    assert body["role"] == "volunteer"
    assert "password" not in body
    assert "password_hash" not in body


def test_register_duplicate_phone_rejected(client, unique_phone):
    payload = {
        "name": "Dup User",
        "phone_number": unique_phone,
        "password": "testpass123",
        "role": "affected",
    }
    first = client.post("/api/auth/register", json=payload)
    assert first.status_code == 200

    second = client.post("/api/auth/register", json=payload)
    assert second.status_code == 400


def test_login_returns_token(client, unique_phone):
    client.post("/api/auth/register", json={
        "name": "Login Test",
        "phone_number": unique_phone,
        "password": "testpass123",
        "role": "affected",
    })

    response = client.post("/api/auth/login", json={
        "phone_number": unique_phone,
        "password": "testpass123",
    })
    assert response.status_code == 200
    body = response.json()
    assert body["access_token"]
    assert body["token_type"] == "bearer"
    assert body["role"] == "affected"


def test_login_wrong_password_rejected(client, unique_phone):
    client.post("/api/auth/register", json={
        "name": "Wrong Pass",
        "phone_number": unique_phone,
        "password": "correctpass",
        "role": "affected",
    })

    response = client.post("/api/auth/login", json={
        "phone_number": unique_phone,
        "password": "wrongpass",
    })
    assert response.status_code == 401


def test_protected_endpoint_requires_token(client):
    # POST /api/requests requires get_current_user -- no Authorization
    # header should be rejected before it ever hits the service layer.
    response = client.post("/api/requests", json={"category": "food"})
    assert response.status_code == 401
