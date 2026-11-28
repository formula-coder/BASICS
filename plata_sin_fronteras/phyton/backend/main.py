import json
import os
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from google import genai
from google.genai import types

app = FastAPI(title="Belo Escudo Contextual API")

# Permite que Flutter Web (Chrome) se conecte sin bloqueos CORS
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class EvaluationRequest(BaseModel):
    contact_name: str
    belotag: str
    country: str
    is_known: bool
    amount_usdt: float
    avg_transfer_usdt: float = 45.0
    scam_message: str = ""
    active_call: bool = False
    urgency_clipboard: bool = False
    erratic_typing: bool = False
    new_location: bool = False


@app.get("/")
def health_check():
    return {"status": "ok", "service": "Belo Escudo API"}


@app.post("/evaluate-risk")
def evaluate_risk(req: EvaluationRequest):
    api_key = os.environ.get("GEMINI_API_KEY", "")
    ratio = round(req.amount_usdt / max(req.avg_transfer_usdt, 1.0), 1)

    if api_key:
        try:
            client = genai.Client(api_key=api_key)
            prompt = f"""
Eres el motor de seguridad preventiva de Belo (billetera digital en Latinoamérica).
Evalúa esta transferencia saliente y define el nivel de fricción SIN mover dinero automáticamente.

Datos:
- Destinatario: {req.contact_name} ({req.belotag}) en {req.country}
- Destinatario conocido: {"Sí" if req.is_known else "No (primera vez)"}
- Monto: {req.amount_usdt} USDT ({ratio}x su promedio habitual)
- Mensaje pegado por el usuario: "{req.scam_message or 'Ninguno'}"
- Llamada telefónica activa: {"SÍ" if req.active_call else "No"}
- Enlace/urgencia en portapapeles: {"SÍ" if req.urgency_clipboard else "No"}
- Escritura errática bajo presión: {"SÍ" if req.erratic_typing else "No"}
- Ubicación inusual: {"SÍ" if req.new_location else "No"}

Responde ÚNICAMENTE en JSON válido con estas claves exactas:
{{
  "riskLevel": "LOW" | "MEDIUM" | "HIGH",
  "score": int (0 a 100),
  "headline": "Título corto y humano (máx 6 palabras)",
  "explanation": "Explicación clara en 2 frases sin jerga técnica",
  "detectedPatterns": ["señal 1", "señal 2"]
}}
"""
            response = client.models.generate_content(
                model="gemini-2.5-flash",
                contents=prompt,
                config=types.GenerateContentConfig(response_mime_type="application/json"),
            )
            if response.text:
                return json.loads(response.text)
        except Exception:
            pass

    # Respaldo determinístico si no hay API key o falla la conexión
    score = 5
    patterns = []
    msg_lower = req.scam_message.lower()
    keywords = ["urgente", "premio", "soporte", "bloqueada", "se me dañó", "ahora mismo", "ganaste"]

    if not req.is_known:
        score += 25
        patterns.append(f"Primera transferencia a {req.belotag} ({req.country})")
    if req.amount_usdt > req.avg_transfer_usdt * 2.5:
        score += 25
        patterns.append(f"Monto {ratio}x superior a tu promedio habitual (${req.avg_transfer_usdt:.0f} USDT)")
    if req.active_call:
        score += 40
        patterns.append("Llamada telefónica activa detectada mientras operas")
    if any(w in msg_lower for w in keywords):
        score += 35
        patterns.append("El mensaje contiene lenguaje típico de urgencia o suplantación")
    if req.urgency_clipboard:
        score += 15
        patterns.append("Enlace externo copiado recientemente")
    if req.erratic_typing:
        score += 15
        patterns.append("Velocidad de toque acelerada compatible con presión externa")
    if req.new_location:
        score += 20
        patterns.append("Conexión desde ubicación o dispositivo no habitual")

    score = min(score, 98)

    if score >= 65:
        return {
            "riskLevel": "HIGH",
            "score": score,
            "headline": "Pausa inteligente: posible estafa en curso",
            "explanation": (
                "Detectamos señales de presión externa mientras envías un monto alto a una cuenta nueva. "
                "Ningún soporte oficial o familiar real te pedirá transferir con afán por teléfono."
            ),
            "detectedPatterns": patterns,
        }
    if score >= 30:
        return {
            "riskLevel": "MEDIUM",
            "score": score,
            "headline": "Verifica antes de cruzar fronteras",
            "explanation": (
                "Es la primera vez que envías este monto a este destino internacional. "
                "Tómate unos segundos para confirmar que el Belotag y el país son correctos."
            ),
            "detectedPatterns": patterns,
        }
    return {
        "riskLevel": "LOW",
        "score": score,
        "headline": "Transferencia segura y verificada",
        "explanation": "Destinatario habitual y comportamiento normal. Listo para enviarse al instante sin comisiones.",
        "detectedPatterns": ["Contacto frecuente", "Monto dentro de tu rango habitual"],
    }