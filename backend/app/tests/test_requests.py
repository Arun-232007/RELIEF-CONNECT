"""Covers the core request lifecycle: submit -> list -> filter ->
change status, plus the NGO summary aggregation that reads off the same
table."""


def test_submit_and_retrieve_request(client, make_authed_user):
    _, headers = make_authed_user("affected")

    create_resp = client.post("/api/requests", json={
        "category": "water",
        "description": "Need drinking water for 4 people",
        "latitude": 13.05,
        "longitude": 80.25,
        "pincode": "600001",
    }, headers=headers)
    assert create_resp.status_code == 200
    created = create_resp.json()
    assert created["category"] == "water"
    assert created["status"] == "pending"

    list_resp = client.get("/api/requests")
    assert list_resp.status_code == 200
    ids = [r["id"] for r in list_resp.json()]
    assert created["id"] in ids


def test_filter_requests_by_category(client, make_authed_user):
    _, headers = make_authed_user("affected")

    client.post("/api/requests", json={"category": "medicine"}, headers=headers)
    client.post("/api/requests", json={"category": "shelter"}, headers=headers)

    response = client.get("/api/requests", params={"category": "medicine"})
    assert response.status_code == 200
    assert all(r["category"] == "medicine" for r in response.json())


def test_update_status_to_verified_does_not_error(client, make_authed_user):
    """Also exercises notify_nearby_volunteers -- with zero volunteers
    registered this should just be a no-op, not a 500."""
    _, headers = make_authed_user("affected")

    create_resp = client.post("/api/requests", json={
        "category": "rescue",
        "latitude": 13.0,
        "longitude": 80.2,
    }, headers=headers)
    request_id = create_resp.json()["id"]

    update_resp = client.patch(f"/api/requests/{request_id}/status", json={
        "status": "verified",
        "urgency": "high",
    })
    assert update_resp.status_code == 200
    body = update_resp.json()
    assert body["status"] == "verified"
    assert body["urgency"] == "high"


def test_ngo_summary_counts_requests(client, make_authed_user):
    _, headers = make_authed_user("affected")

    before = client.get("/api/ngos/summary").json()["total_requests"]

    client.post("/api/requests", json={"category": "food"}, headers=headers)
    client.post("/api/requests", json={"category": "food"}, headers=headers)

    after_resp = client.get("/api/ngos/summary")
    assert after_resp.status_code == 200
    after = after_resp.json()
    assert after["total_requests"] == before + 2
    assert after["by_category"]["food"] >= 2
    assert "by_status" in after
    assert "by_urgency" in after
