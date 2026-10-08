"""
Alembic environment. Wired to the same Base/engine everything else in
the app uses (app.core.database) and to Settings.DATABASE_URL (app.core.config)
so migrations always target the same database the API talks to -- no
separate DB URL to keep in sync.

Usage (from backend/):
    alembic revision --autogenerate -m "describe the change"
    alembic upgrade head

Note: main.py still calls Base.metadata.create_all() on startup for
hackathon convenience (spin up a fresh DB with zero steps). Once the
schema is under migrations, that's the pattern to phase out in favor of
`alembic upgrade head` as the only way tables get created/changed --
running both against a real (non-empty) database can conflict.
"""
from logging.config import fileConfig

from sqlalchemy import engine_from_config, pool
from alembic import context

# Make sure `app` is importable when Alembic runs from backend/.
import os
import sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))

from app.core.config import settings
from app.core.database import Base

# Import every model so it's registered on Base.metadata before Alembic
# compares it to the live database -- a model not imported here is
# invisible to autogenerate, even though it works fine at runtime.
from app.models import (  # noqa: F401
    user,
    volunteer,
    ngo,
    relief_request,
    request_photo,
    assignment,
    location,
    shelter,
    hospital,
    relief_centre,
    blocked_road,
    affected_zone,
    alert,
    notification,
    sync_log,
)

config = context.config
config.set_main_option("sqlalchemy.url", settings.DATABASE_URL)

if config.config_file_name is not None:
    fileConfig(config.config_file_name)

target_metadata = Base.metadata


def run_migrations_offline() -> None:
    url = config.get_main_option("sqlalchemy.url")
    context.configure(
        url=url,
        target_metadata=target_metadata,
        literal_binds=True,
        dialect_opts={"paramstyle": "named"},
    )
    with context.begin_transaction():
        context.run_migrations()


def run_migrations_online() -> None:
    connectable = engine_from_config(
        config.get_section(config.config_ini_section, {}),
        prefix="sqlalchemy.",
        poolclass=pool.NullPool,
    )
    with connectable.connect() as connection:
        context.configure(connection=connection, target_metadata=target_metadata)
        with context.begin_transaction():
            context.run_migrations()


if context.is_offline_mode():
    run_migrations_offline()
else:
    run_migrations_online()
