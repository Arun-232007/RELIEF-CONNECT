"""
Reusable FastAPI dependencies: "who is the current logged-in user",
and role-based guards like "require this endpoint to be admin-only".
Every protected route imports get_current_user (or a role-specific
wrapper) from here instead of re-writing auth checks per route.

Uses HTTPBearer (not OAuth2PasswordBearer) because our /api/auth/login
takes a JSON body (phone_number/password, see schemas/auth.py), not
OAuth2's username/password form -- OAuth2PasswordBearer's Swagger
"Authorize" popup POSTs a form to the token URL and expects a form back,
which doesn't match our login endpoint and fails with 422. HTTPBearer
just means "read whatever's in the Authorization: Bearer <token>
header" and gives Swagger a single paste-your-token field instead.
"""
import uuid
from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
from sqlalchemy.orm import Session
from jose import JWTError

from app.core.database import get_db
from app.core.security import decode_access_token
from app.models.user import User

bearer_scheme = HTTPBearer()


def get_current_user(
    credentials: HTTPAuthorizationCredentials = Depends(bearer_scheme),
    db: Session = Depends(get_db),
) -> User:
    token = credentials.credentials
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
    )
    try:
        payload = decode_access_token(token)
        user_id: str = payload.get("sub")
        if user_id is None:
            raise credentials_exception
    except JWTError:
        raise credentials_exception

    try:
        user_uuid = uuid.UUID(user_id)
    except ValueError:
        raise credentials_exception

    user = db.query(User).filter(User.id == user_uuid).first()
    if user is None:
        raise credentials_exception
    return user


def require_role(*allowed_roles: str):
    """Usage: Depends(require_role('admin')) or Depends(require_role('admin', 'ngo'))"""
    def role_checker(current_user: User = Depends(get_current_user)) -> User:
        if current_user.role not in allowed_roles:
            raise HTTPException(status_code=403, detail="Not authorized for this action")
        return current_user
    return role_checker