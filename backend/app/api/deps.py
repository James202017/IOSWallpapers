from fastapi import Header, HTTPException


def get_current_user_id(x_user_id: str | None = Header(default=None)) -> str:
    # MVP: в проде заменить на JWT decode
    if not x_user_id:
        raise HTTPException(status_code=401, detail='Missing X-User-Id header')
    return x_user_id
