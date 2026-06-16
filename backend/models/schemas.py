from pydantic import BaseModel
from typing import Optional

class MessageRequest(BaseModel):
    user_id: str
    message: str
    mode: Optional[str] = "chat"  # chat | prof | coach | jeu

class MessageResponse(BaseModel):
    reply: str
    mode: str
    detected_mode: Optional[str] = None