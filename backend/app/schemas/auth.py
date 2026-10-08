from pydantic import BaseModel


class RegisterRequest(BaseModel):
    name: str
    phone_number: str
    password: str
    role: str  # affected | volunteer | ngo | admin
    preferred_language: str = "en"


class LoginRequest(BaseModel):
    phone_number: str
    password: str


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    role: str
