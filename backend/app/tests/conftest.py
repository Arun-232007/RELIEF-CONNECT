"""
Shared pytest fixtures.

Note: several models (VolunteerProfile.skills/resources, every id column)
use Postgres-specific types (ARRAY, UUID), so these tests need a real
Postgres to run against -- SQLite won't work here. Easiest path: reuse the
same Postgres your app already runs against via docker-compose.

    docker-compose up -d db
    cd backend
    pytest

By default this points at the same DATABASE_URL as the app (see
core/config.py / .env). Point it at a separate database instead by setting
TEST_DATABASE_URL, so tests don't create/drop tables against real dev data:

    TEST_DATABASE_URL=postgresql://postgres:postgres@localhost:5432/reliefconnect_test pytest
"""
import os

import pytest
from fastapi.testclient import TestClient
from sqlalchemy import create_engine
from sqlalchemy.orm import sessionmaker

from app.core.config import settings
from app.core.database import Base, get_db
from app.main import app

TEST_DATABASE_URL = os.environ.get("TEST_DATABASE_URL", settings.DATABASE_URL)

engine = create_engine(TEST_DATABASE_URL)
TestingSessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)


@pytest.fixture(scope="session", autouse=True)
def _create_test_schema():
    """Creates all tables once for the test session, drops them after.
    If you're pointing this at a database that already has your dev data,
    this will NOT drop pre-existing rows in other tables (create_all only
    adds missing tables) -- but it's still safer to use a dedicated
    TEST_DATABASE_URL as noted above."""
    Base.metadata.create_all(bind=engine)
    yield
    Base.metadata.drop_all(bind=engine)


@pytest.fixture()
def db_session():
    session = TestingSessionLocal()
    try:
        yield session
    finally:
        session.close()


@pytest.fixture()
def client(db_session):
    def _override_get_db():
        try:
            yield db_session
        finally:
            pass

    app.dependency_overrides[get_db] = _override_get_db
    with TestClient(app) as test_client:
        yield test_client
    app.dependency_overrides.clear()


@pytest.fixture()
def unique_phone():
    """A fresh phone number per test so register() doesn't collide with
    a previous test run's leftover row."""
    import uuid
    return f"9{str(uuid.uuid4().int)[:9]}"


@pytest.fixture()
def make_authed_user(client):
    """Registers + logs in a user with the given role, returns
    (user_response_json, auth_headers). Call it as make_authed_user("affected")."""
    import uuid

    def _make(role: str = "affected"):
        phone = f"9{str(uuid.uuid4().int)[:9]}"
        register_resp = client.post("/api/auth/register", json={
            "name": f"Test {role.title()}",
            "phone_number": phone,
            "password": "testpass123",
            "role": role,
        })
        assert register_resp.status_code == 200, register_resp.text

        login_resp = client.post("/api/auth/login", json={
            "phone_number": phone,
            "password": "testpass123",
        })
        assert login_resp.status_code == 200, login_resp.text
        token = login_resp.json()["access_token"]

        return register_resp.json(), {"Authorization": f"Bearer {token}"}

    return _make
