"""Covers POST /api/requests/{id}/photo -- the file-upload endpoint,
saved to local disk under settings.UPLOAD_DIR for the hackathon."""
import io


def test_upload_photo_attaches_to_request(client, make_authed_user):
    _, headers = make_authed_user("affected")

    create_resp = client.post("/api/requests", json={"category": "food"}, headers=headers)
    request_id = create_resp.json()["id"]

    fake_image = io.BytesIO(b"not a real jpeg but has the right content-type")
    upload_resp = client.post(
        f"/api/requests/{request_id}/photo",
        files={"file": ("photo.jpg", fake_image, "image/jpeg")},
        headers=headers,
    )
    assert upload_resp.status_code == 200
    body = upload_resp.json()
    assert body["request_id"] == request_id
    assert body["photo_url"].startswith("/uploads/")

    # The request's own photo_url should now be populated too.
    list_resp = client.get("/api/requests", params={"category": "food"})
    matching = [r for r in list_resp.json() if r["id"] == request_id]
    assert matching and matching[0]["photo_url"] == body["photo_url"]


def test_upload_rejects_wrong_file_type(client, make_authed_user):
    _, headers = make_authed_user("affected")
    create_resp = client.post("/api/requests", json={"category": "food"}, headers=headers)
    request_id = create_resp.json()["id"]

    fake_file = io.BytesIO(b"just some text")
    response = client.post(
        f"/api/requests/{request_id}/photo",
        files={"file": ("notes.txt", fake_file, "text/plain")},
        headers=headers,
    )
    assert response.status_code == 400


def test_upload_to_nonexistent_request_404s(client, make_authed_user):
    _, headers = make_authed_user("affected")
    fake_image = io.BytesIO(b"fake")
    response = client.post(
        "/api/requests/00000000-0000-0000-0000-000000000000/photo",
        files={"file": ("photo.jpg", fake_image, "image/jpeg")},
        headers=headers,
    )
    assert response.status_code == 404
