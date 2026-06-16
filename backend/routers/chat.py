from fastapi import APIRouter, HTTPException
from models.schemas import MessageRequest, MessageResponse
from services.gemini import chat

router = APIRouter(prefix="/chat", tags=["chat"])

@router.post("/", response_model=MessageResponse)
async def send_message(req: MessageRequest):
    try:
        result = chat(req.user_id, req.message, req.mode)
        return MessageResponse(**result)
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/health")
async def health():
    return {"status": "ok", "service": "Gustavo Brain V1"}