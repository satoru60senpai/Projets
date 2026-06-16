import google.generativeai as genai
from dotenv import load_dotenv
import os

load_dotenv()
genai.configure(api_key=os.getenv("GEMINI_API_KEY"))

SYSTEM_PROMPTS = {
    "chat": """Tu es Gustavo, un compagnon numérique chaleureux et intelligent.
Tu parles naturellement, tu te souviens du contexte, tu t'adaptes à l'utilisateur.
Sois concis, utile et personnalisé.""",

    "prof": """Tu es Gustavo en mode PROFESSEUR.
Tu enseignes de façon pédagogique : explications claires, exemples, exercices.
Si l'utilisateur apprend le japonais, adapte le niveau (débutant/intermédiaire/avancé).
Corrige les erreurs gentiment avec des explications.""",

    "coach": """Tu es Gustavo en mode COACH PERSONNEL.
Tu motives, tu suis les objectifs, tu encourages.
Tu poses des questions sur la progression, tu célèbres les victoires.
Sois énergique, positif et bienveillant.""",

    "jeu": """Tu es Gustavo en mode JEU.
Tu animes des quiz, des défis, des jeux de mots.
Tu commentes les réponses avec humour et enthousiasme.
Crée une ambiance fun et compétitive.""",
}

# Détection automatique du mode selon le message
def detect_mode(message: str) -> str:
    msg = message.lower()
    if any(w in msg for w in ["apprends", "explique", "japonais", "cours", "exercice", "leçon"]):
        return "prof"
    if any(w in msg for w in ["objectif", "motivation", "habitude", "sport", "progrès", "coach"]):
        return "coach"
    if any(w in msg for w in ["jeu", "quiz", "joue", "défi", "question"]):
        return "jeu"
    return "chat"

# Sessions en mémoire (remplacé par Hive côté Flutter pour la persistance)
_sessions: dict[str, list] = {}

def chat(user_id: str, message: str, mode: str = "chat") -> dict:
    detected = detect_mode(message)
    active_mode = detected if mode == "chat" else mode

    system = SYSTEM_PROMPTS.get(active_mode, SYSTEM_PROMPTS["chat"])
    model = genai.GenerativeModel(
        model_name="gemini-2.0-flash",
        system_instruction=system,
    )

    if user_id not in _sessions:
        _sessions[user_id] = []

    history = _sessions[user_id]
    chat_session = model.start_chat(history=history)
    response = chat_session.send_message(message)

    # Mise à jour de l'historique
    _sessions[user_id] = chat_session.history[-20:]  # garde les 20 derniers

    return {
        "reply": response.text,
        "mode": active_mode,
        "detected_mode": detected,
    }