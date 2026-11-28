import json
import os
import time
import streamlit as st
from google import genai
from google.genai import types

st.set_page_config(
    page_title="Belo • Plata sin fronteras",
    page_icon="🛡️",
    layout="wide",
    initial_sidebar_state="collapsed",
)

# --- ESTILOS GLOBALES (ESTÉTICA PORTAL BANCARIO LIMPIO TIPO BANCOLOMBIA) ---
st.markdown(
    """
    <style>
    /* Forzar fondo claro editorial en toda la app */
    .stApp {
        background-color: #FFFFFF;
        color: #2C2A29;
        font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
    }
    .block-container {
        padding-top: 0rem !important;
        padding-bottom: 2.5rem !important;
        max-width: 1220px;
    }
    header[data-testid="stHeader"] {
        display: none;
    }

    /* 1. Barra superior oscura */
    .top-utility-bar {
        background-color: #2C2A29;
        color: #F4F5F7;
        font-size: 12px;
        padding: 7px 24px;
        border-radius: 0 0 8px 8px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 10px;
    }
    .top-utility-bar span {
        margin-right: 16px;
        opacity: 0.9;
    }

    /* 2. Hero Banner principal */
    .hero-wrapper {
        background-color: #F8F9FA;
        border: 1px solid #EAECEF;
        border-radius: 16px;
        padding: 28px 32px;
        margin-top: 8px;
        margin-bottom: 18px;
        position: relative;
    }
    .hero-badge {
        display: inline-block;
        background-color: #FDDA24;
        color: #2C2A29;
        font-weight: 700;
        font-size: 11px;
        padding: 4px 10px;
        border-radius: 999px;
        margin-bottom: 10px;
        text-transform: uppercase;
    }
    .hero-title {
        font-size: 36px;
        font-weight: 800;
        line-height: 1.12;
        color: #2C2A29;
        margin: 0 0 12px 0;
        letter-spacing: -0.8px;
    }
    .hero-sub {
        font-size: 15px;
        color: #525252;
        line-height: 1.5;
        margin-bottom: 16px;
    }
    .floating-notice {
        background: #FFFFFF;
        border: 1px solid #E5E7EB;
        border-radius: 10px;
        padding: 10px 14px;
        font-size: 12px;
        color: #2C2A29;
        box-shadow: 0 4px 12px rgba(0,0,0,0.06);
        margin-bottom: 8px;
    }

    /* 3. Tarjetas "Pensando en ti te recomendamos" */
    .rec-card {
        border-radius: 12px;
        overflow: hidden;
        border: 1px solid #E5E7EB;
        box-shadow: 0 4px 14px rgba(0,0,0,0.04);
        margin-bottom: 8px;
    }
    .rec-top {
        height: 105px;
        display: flex;
        align-items: center;
        justify-content: center;
        font-size: 42px;
        background-color: #F3F4F6;
    }
    .rec-body-yellow {
        background-color: #FDDA24;
        color: #2C2A29;
        padding: 20px;
        min-height: 175px;
    }
    .rec-body-green {
        background-color: #00C389;
        color: #FFFFFF;
        padding: 20px;
        min-height: 175px;
    }
    .rec-tag {
        font-size: 11px;
        font-weight: 700;
        text-transform: uppercase;
        opacity: 0.85;
        margin-bottom: 6px;
    }
    .rec-heading {
        font-size: 19px;
        font-weight: 800;
        line-height: 1.2;
        margin-bottom: 8px;
    }
    .rec-desc {
        font-size: 13px;
        line-height: 1.4;
        opacity: 0.92;
    }

    /* 4. Sección Preguntas (Tarjeta Naranja + FAQ) */
    .orange-bot-card {
        background-color: #FF7F41;
        color: #2C2A29;
        border-radius: 12px;
        padding: 24px;
        min-height: 220px;
    }
    .faq-item {
        background-color: #FFFFFF;
        border: 1px solid #E5E7EB;
        border-radius: 8px;
        padding: 12px 16px;
        margin-bottom: 8px;
        font-size: 13px;
        font-weight: 600;
        color: #2C2A29;
        display: flex;
        justify-content: space-between;
        align-items: center;
    }

    /* 5. Tarjetas "Conoce más de nuestros productos" */
    .prod-card {
        background-color: #FFFFFF;
        border: 1px solid #E5E7EB;
        border-radius: 12px;
        padding: 22px;
        min-height: 210px;
        box-shadow: 0 2px 10px rgba(0,0,0,0.03);
    }

    /* 6. Franja Verde Esmeralda */
    .emerald-banner {
        background-color: #00B388;
        color: #FFFFFF;
        border-radius: 14px;
        padding: 28px 36px;
        margin: 22px 0;
    }

    /* 7. Barra inferior fija tipo "Nos encargamos de tu protección" */
    .protection-footer {
        background-color: #007A5E;
        color: #FFFFFF;
        text-align: center;
        padding: 12px;
        border-radius: 12px 12px 0 0;
        font-weight: 700;
        font-size: 14px;
        margin-top: 24px;
    }

    /* Tarjeta de saldo dentro de la billetera */
    .belo-wallet-card {
        background: linear-gradient(135deg, #2C2A29 0%, #4338CA 100%);
        border-radius: 18px;
        padding: 20px;
        color: white;
        margin-bottom: 14px;
    }
    .tx-row {
        background-color: #F8F9FA;
        border: 1px solid #E5E7EB;
        border-radius: 10px;
        padding: 10px 14px;
        margin-bottom: 8px;
        display: flex;
        justify-content: space-between;
        align-items: center;
        color: #2C2A29;
    }

    /* Botones estilizados */
    div.stButton > button[kind="primary"] {
        background-color: #FDDA24 !important;
        color: #2C2A29 !important;
        border: none !important;
        border-radius: 999px !important;
        font-weight: 700 !important;
        padding: 0.45rem 1.2rem !important;
    }
    div.stButton > button[kind="primary"]:hover {
        background-color: #f3ce0b !important;
    }
    div.stButton > button[kind="secondary"] {
        border-radius: 999px !important;
        border: 1px solid #2C2A29 !important;
        color: #2C2A29 !important;
        background-color: #FFFFFF !important;
        font-weight: 600 !important;
    }
    </style>
    """,
    unsafe_allow_html=True,
)

# --- DATOS SIMULADOS ---
USER_PROFILE = {
    "name": "Mateo Silva",
    "belotag": "@mateo.silva",
    "country": "Colombia",
    "avg_transfer_usdt": 45.0,
    "trusted_contact": {
        "name": "Camila Silva (Hermana)",
        "belotag": "@cami.silva",
    },
}

FX_RATES = {
    "COP (Colombia)": {"rate": 4180.0, "symbol": "$", "decimals": 0},
    "ARS (Argentina)": {"rate": 1150.0, "symbol": "$", "decimals": 0},
    "BRL (Brasil)": {"rate": 5.75, "symbol": "R$", "decimals": 2},
}

CONTACTS = {
    "c1": {
        "name": "Valentina Rojas",
        "belotag": "@valen.rojas",
        "country": "Argentina (ARS)",
        "is_known": True,
        "flag": "🇦🇷",
    },
    "c2": {
        "name": "Soporte Oficial Premio",
        "belotag": "@soporte.premio99",
        "country": "Brasil (Pix / BRL)",
        "is_known": False,
        "flag": "🇧🇷",
    },
    "c3": {
        "name": "Carlos Mendoza",
        "belotag": "@carlos.mx",
        "country": "México (MXN)",
        "is_known": False,
        "flag": "🇲🇽",
    },
}

INITIAL_TRANSACTIONS = [
    {
        "icon": "💸",
        "title": "Envío a @valen.rojas",
        "subtitle": "Hoy • Argentina (0% comisión)",
        "amount": "-$40.00 USDT",
        "color": "#2C2A29",
    },
    {
        "icon": "📷",
        "title": "Pago QR Pix • Café São Paulo",
        "subtitle": "Ayer • Brasil (Conversión auto)",
        "amount": "-$6.50 USDT",
        "color": "#2C2A29",
    },
    {
        "icon": "📈",
        "title": "Rendimiento Reserva USDT",
        "subtitle": "Hace 2 días • 10% APY",
        "amount": "+$0.35 USDT",
        "color": "#00875A",
    },
]

# --- ESTADO DE SESIÓN ---
defaults = {
    "view": "PORTAL",  # PORTAL (Página introducción) | WALLET (App + Simulador)
    "screen": "HOME",  # HOME | SEND | QR_PAY | VAULT | SHIELD | SUCCESS | PROTECTED
    "balance_usdt": 640.50,
    "vault_usdt": 120.00,
    "hide_balance": False,
    "selected_fx": "COP (Colombia)",
    "beginner_mode": False,
    "contact_id": "c1",
    "amount_usdt": 40.0,
    "scam_message": "",
    "active_call": False,
    "new_location": False,
    "erratic_typing": False,
    "urgency_clipboard": False,
    "analysis": None,
    "countdown_done": False,
    "trusted_approved": False,
    "last_action_msg": "",
    "faq_answer": "",
    "transactions": INITIAL_TRANSACTIONS.copy(),
}
for k, v in defaults.items():
    if k not in st.session_state:
        st.session_state[k] = v


def go_to_wallet(target_screen: str = "HOME", beginner: bool = False):
    st.session_state.view = "WALLET"
    st.session_state.screen = target_screen
    if beginner:
        st.session_state.beginner_mode = True
    st.rerun()


def add_transaction(icon: str, title: str, subtitle: str, amount: str, color: str = "#2C2A29"):
    st.session_state.transactions.insert(
        0,
        {
            "icon": icon,
            "title": title,
            "subtitle": subtitle,
            "amount": amount,
            "color": color,
        },
    )


# --- MOTOR DE RIESGO CON IA + FALLBACK ---
def evaluate_transaction_risk(contact: dict, amount: float, signals: dict, message_text: str) -> dict:
    api_key = os.environ.get("GEMINI_API_KEY", "")
    ratio_vs_avg = round(amount / USER_PROFILE["avg_transfer_usdt"], 1)

    if api_key:
        try:
            client = genai.Client(api_key=api_key)
            prompt = f"""
Eres el motor de seguridad preventiva de Belo (billetera digital en Latinoamérica).
Evalúa esta transferencia saliente y define el nivel de fricción SIN mover dinero automáticamente.

Contexto del usuario:
- Promedio habitual de envío: {USER_PROFILE['avg_transfer_usdt']} USDT
- Destinatario: {contact['name']} ({contact['belotag']}) en {contact['country']}
- Destinatario conocido previamente: {"Sí" if contact['is_known'] else "No (primera vez)"}
- Monto a enviar: {amount} USDT ({ratio_vs_avg}x su promedio habitual)
- Mensaje recibido por el usuario (si lo pegó): "{message_text or 'Ninguno'}"

Señales de sesión detectadas:
- Llamada telefónica activa: {"SÍ" if signals['active_call'] else "No"}
- Ubicación/dispositivo inusual: {"SÍ" if signals['new_location'] else "No"}
- Velocidad de escritura errática: {"SÍ" if signals['erratic_typing'] else "No"}
- Urgencia en portapapeles: {"SÍ" if signals['urgency_clipboard'] else "No"}

Responde ÚNICAMENTE en JSON con estas claves exactas:
{{
  "riskLevel": "LOW" | "MEDIUM" | "HIGH",
  "score": int (0 a 100),
  "headline": "Título corto y claro (máx 6 palabras)",
  "explanation": "Explicación humana en 2 frases sin jerga técnica",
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

    score = 5
    patterns = []
    msg_lower = (message_text or "").lower()
    scam_keywords = ["urgente", "premio", "soporte", "bloqueada", "se me dañó", "ahora mismo", "clave", "ganaste"]

    if not contact["is_known"]:
        score += 25
        patterns.append(f"Primera transferencia a {contact['belotag']} ({contact['country']})")
    if amount > USER_PROFILE["avg_transfer_usdt"] * 2.5:
        score += 25
        patterns.append(f"Monto {ratio_vs_avg}x superior a tu promedio habitual (${USER_PROFILE['avg_transfer_usdt']} USDT)")
    if signals["active_call"]:
        score += 40
        patterns.append("Llamada telefónica activa detectada mientras operas")
    if any(word in msg_lower for word in scam_keywords):
        score += 35
        patterns.append("El mensaje pegado contiene lenguaje típico de ingeniería social o urgencia")
    if signals["urgency_clipboard"]:
        score += 15
        patterns.append("Enlace o texto copiado desde fuente externa no verificada")
    if signals["erratic_typing"]:
        score += 15
        patterns.append("Interacción acelerada compatible con presión externa")
    if signals["new_location"]:
        score += 20
        patterns.append("Inicio de sesión desde ubicación o red no habitual")

    score = min(score, 98)

    if score >= 65:
        return {
            "riskLevel": "HIGH",
            "score": score,
            "headline": "Pausa inteligente: posible estafa en curso",
            "explanation": (
                "Detectamos señales fuertes de presión externa mientras envías un monto alto a una cuenta nueva. "
                "Ningún soporte oficial o familiar real te pedirá transferir con afán."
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
        "detectedPatterns": ["Contacto frecuente", "Monto dentro de tu rango normal"],
    }


# ==============================================================================
# BARRA SUPERIOR DE NAVEGACIÓN (SIEMPRE VISIBLE COMO EN LA PÁGINA DE REFERENCIA)
# ==============================================================================
st.markdown(
    """
    <div class="top-utility-bar">
        <div>
            <span><b>Personas</b></span>
            <span>Migrantes y Familias</span>
            <span>Freelancers LATAM</span>
            <span>Sin Banco</span>
            <span>Blog</span>
        </div>
        <div>
            <span>Transparencia</span>
            <span>Escudo Anti-Estafa IA</span>
        </div>
    </div>
    """,
    unsafe_allow_html=True,
)

nav1, nav2, nav3, nav4 = st.columns([1.4, 2.4, 1.1, 0.9])
with nav1:
    st.markdown("### 〰️ **belo**")
with nav2:
    st.markdown(
        "<div style='padding-top:10px; font-size:14px; color:#525252;'>"
        "<b>Inicio</b> &nbsp;&nbsp; Sin Fronteras &nbsp;&nbsp; Dólares Digitales &nbsp;&nbsp; Educación Financiera"
        "</div>",
        unsafe_allow_html=True,
    )
with nav3:
    if st.session_state.view == "WALLET":
        if st.button("← Volver al inicio", use_container_width=True, key="nav_back_portal"):
            st.session_state.view = "PORTAL"
            st.rerun()
    else:
        if st.button("Trámites digitales", use_container_width=True, key="nav_tramites"):
            go_to_wallet("SEND")
with nav4:
    if st.button("Entrar", type="primary", use_container_width=True, key="nav_entrar"):
        go_to_wallet("HOME")

st.markdown("<hr style='margin:6px 0 14px 0; border-color:#EAECEF;'>", unsafe_allow_html=True)


# ==============================================================================
# VISTA 1: PÁGINA DE INTRODUCCIÓN / PORTAL WEB)
# ==============================================================================
if st.session_state.view == "PORTAL":
    hero_left, hero_right = st.columns([1.45, 0.55], gap="large")
    with hero_left:
        st.markdown(
            """
            <div class="hero-wrapper">
                <span class="hero-badge">Plata sin fronteras</span>
                <h1 class="hero-title">Envía, recibe y protege tus dólares digitales</h1>
                <p class="hero-sub">
                    Una experiencia simple para mover USDT, pagar a amigos y familiares,
                    y evitar estafas antes de confirmar una operación.
                </p>
            </div>
            """,
            unsafe_allow_html=True,
        )
        c1, c2 = st.columns(2)
        with c1:
            st.markdown(
                """
                <div class="rec-card">
                    <div class="rec-top">💱</div>
                    <div class="rec-body-yellow">
                        <div class="rec-tag">Envía al exterior</div>
                        <div class="rec-heading">Un número de contacto. Cero comisiones.</div>
                        <div class="rec-desc">Convierte USDT a moneda local al instante.</div>
                    </div>
                </div>
                """,
                unsafe_allow_html=True,
            )
            if st.button("Enviar dinero", use_container_width=True, key="portal_send"):
                go_to_wallet("SEND")
        with c2:
            st.markdown(
                """
                <div class="rec-card">
                    <div class="rec-top">🛡️</div>
                    <div class="rec-body-green">
                        <div class="rec-tag">Protección inteligente</div>
                        <div class="rec-heading">Pausa antes de mover tu plata.</div>
                        <div class="rec-desc">Detecta urgencias y señales sospechosas en tiempo real.</div>
                    </div>
                </div>
                """,
                unsafe_allow_html=True,
            )
            if st.button("Conocer el escudo", use_container_width=True, key="portal_shield"):
                go_to_wallet("SEND", beginner=True)

    with hero_right:
        st.markdown(
            "<div class='floating-notice'>🔒 Tu dinero permanece bajo control mientras verificas la operación.</div>",
            unsafe_allow_html=True,
        )
        st.markdown(
            "<div class='floating-notice'>🌎 Recibe en moneda local sin complicaciones.</div>",
            unsafe_allow_html=True,
        )
        st.markdown(
            "<div class='floating-notice'>🤝 Confirma con un contacto de confianza ante señales de alto riesgo.</div>",
            unsafe_allow_html=True,
        )

else:
    if st.session_state.screen == "HOME":
        balance_col, actions_col = st.columns([1.05, 0.95], gap="large")
        with balance_col:
            st.markdown(
                f"""
                <div class="belo-wallet-card">
                    <div style="font-size:13px; opacity:.75;">Saldo disponible</div>
                    <div style="font-size:34px; font-weight:800;">
                        {'••••••' if st.session_state.hide_balance else f"${st.session_state.balance_usdt:,.2f} USDT"}
                    </div>
                    <div style="font-size:12px; margin-top:8px;">Reserva protegida: ${st.session_state.vault_usdt:,.2f} USDT</div>
                </div>
                """,
                unsafe_allow_html=True,
            )
            if st.button("Ocultar/mostrar saldo", use_container_width=True):
                st.session_state.hide_balance = not st.session_state.hide_balance
                st.rerun()

        with actions_col:
            st.subheader("Acciones rápidas")
            if st.button("Enviar", type="primary", use_container_width=True, key="home_send"):
                st.session_state.screen = "SEND"
                st.rerun()
            if st.button("Reserva protegida", use_container_width=True, key="home_vault"):
                st.session_state.screen = "VAULT"
                st.rerun()

        st.subheader("Actividad reciente")
        for transaction in st.session_state.transactions:
            st.markdown(
                f"""
                <div class="tx-row">
                    <div><span style="font-size:20px;">{transaction['icon']}</span>
                    <b>{transaction['title']}</b><br>
                    <small>{transaction['subtitle']}</small></div>
                    <div style="color:{transaction['color']}; font-weight:800;">{transaction['amount']}</div>
                </div>
                """,
                unsafe_allow_html=True,
            )

    elif st.session_state.screen == "SEND":
        app_col, simulator_col = st.columns([1.1, 0.9], gap="large")
        with app_col:
            st.subheader("Enviar dinero")
            contact_id = st.selectbox(
                "Destinatario",
                options=list(CONTACTS.keys()),
                index=list(CONTACTS.keys()).index(st.session_state.contact_id),
                format_func=lambda cid: f"{CONTACTS[cid]['flag']} {CONTACTS[cid]['name']} ({CONTACTS[cid]['belotag']})",
                key="send_contact",
            )
            st.session_state.contact_id = contact_id

            amount = st.number_input(
                "Monto (USDT)",
                min_value=1.0,
                max_value=float(st.session_state.balance_usdt),
                value=float(min(st.session_state.amount_usdt, st.session_state.balance_usdt)),
                step=10.0,
                key="send_amount",
            )
            st.session_state.amount_usdt = amount

            scam_message = st.text_area(
                "Mensaje recibido (opcional)",
                value=st.session_state.scam_message,
                placeholder="Pega aquí el mensaje de soporte, premio o urgencia...",
                key="scam_message",
            )
            st.session_state.scam_message = scam_message

            if st.button("Continuar envío", type="primary", use_container_width=True, key="continue_send"):
                signals = {
                    "active_call": st.session_state.active_call,
                    "new_location": st.session_state.new_location,
                    "erratic_typing": st.session_state.erratic_typing,
                    "urgency_clipboard": st.session_state.urgency_clipboard,
                }
                with st.spinner("Analizando contexto de seguridad..."):
                    result = evaluate_transaction_risk(
                        CONTACTS[contact_id],
                        amount,
                        signals,
                        scam_message,
                    )
                st.session_state.analysis = result
                st.session_state.countdown_done = False
                st.session_state.trusted_approved = False
                if result["riskLevel"] == "LOW":
                    st.session_state.screen = "SUCCESS"
                else:
                    st.session_state.screen = "SHIELD"
                st.rerun()

        with simulator_col:
            st.subheader("Simulador de contexto")
            if st.button("1. Habitual", use_container_width=True, key="scenario_1"):
                st.session_state.contact_id = "c1"
                st.session_state.amount_usdt = 40.0
                st.session_state.active_call = False
                st.session_state.new_location = False
                st.session_state.erratic_typing = False
                st.session_state.urgency_clipboard = False
                st.session_state.scam_message = ""
                st.rerun()
            if st.button("2. Alerta media", use_container_width=True, key="scenario_2"):
                st.session_state.contact_id = "c3"
                st.session_state.amount_usdt = 180.0
                st.session_state.active_call = False
                st.session_state.new_location = True
                st.session_state.erratic_typing = True
                st.session_state.urgency_clipboard = False
                st.session_state.scam_message = "Necesito que respondas ahora para completar el trámite"
                st.rerun()
            if st.button("3. Posible estafa", use_container_width=True, key="scenario_3"):
                st.session_state.contact_id = "c2"
                st.session_state.amount_usdt = 450.0
                st.session_state.active_call = True
                st.session_state.new_location = False
                st.session_state.erratic_typing = True
                st.session_state.urgency_clipboard = True
                st.session_state.scam_message = "Urgente: eres ganador, envía ahora tu clave y una comisión"
                st.rerun()

            st.divider()
            st.session_state.active_call = st.toggle("📞 Llamada activa", value=st.session_state.active_call)
            st.session_state.urgency_clipboard = st.toggle("📋 Texto o enlace urgente", value=st.session_state.urgency_clipboard)
            st.session_state.erratic_typing = st.toggle("⚡ Escritura errática", value=st.session_state.erratic_typing)
            st.session_state.new_location = st.toggle("🌍 Ubicación inusual", value=st.session_state.new_location)

    elif st.session_state.screen == "SHIELD":
        analysis = st.session_state.analysis or {"riskLevel": "MEDIUM", "score": 30, "headline": "Verifica la operación", "explanation": "", "detectedPatterns": []}
        is_high = analysis["riskLevel"] == "HIGH"
        if is_high:
            st.error(f"🚨 {analysis['headline']} · Riesgo {analysis['score']}/100")
        else:
            st.warning(f"⚠️ {analysis['headline']} · Riesgo {analysis['score']}/100")
        st.write(analysis["explanation"])
        for pattern in analysis["detectedPatterns"]:
            st.markdown(f"- {pattern}")

        if not st.session_state.countdown_done:
            wait_seconds = 10 if is_high else 5
            timer = st.empty()
            for sec in range(wait_seconds, 0, -1):
                timer.info(f"Pausa inteligente activa: tómate {sec} segundos")
                time.sleep(1)
            timer.empty()
            st.session_state.countdown_done = True

        if is_high:
            st.info(f"Confirma con {USER_PROFILE['trusted_contact']['name']} antes de liberar el envío.")
            if st.button("Simular aprobación de familiar", use_container_width=True, key="trusted_approval"):
                st.session_state.trusted_approved = True
                st.rerun()

        col_cancel, col_vault, col_release = st.columns(3)
        if col_cancel.button("Cancelar", use_container_width=True, key="shield_cancel"):
            st.session_state.screen = "SEND"
            st.rerun()
        if col_vault.button("Mover a reserva", use_container_width=True, key="shield_vault"):
            st.session_state.balance_usdt = round(st.session_state.balance_usdt - st.session_state.amount_usdt, 2)
            st.session_state.vault_usdt = round(st.session_state.vault_usdt + st.session_state.amount_usdt, 2)
            st.session_state.screen = "PROTECTED"
            st.rerun()
        can_release = not is_high or st.session_state.trusted_approved
        if col_release.button("Liberar envío", type="primary", use_container_width=True, disabled=not can_release, key="shield_release"):
            st.session_state.screen = "SUCCESS"
            st.rerun()

    elif st.session_state.screen == "SUCCESS":
        contact = CONTACTS[st.session_state.contact_id]
        st.success("¡Dinero enviado!")
        st.write(
            f"Se acreditaron ${st.session_state.amount_usdt:.2f} USDT "
            f"a {contact['name']} ({contact['belotag']})."
        )
        st.session_state.balance_usdt = round(
            st.session_state.balance_usdt - st.session_state.amount_usdt,
            2,
        )
        add_transaction(
            "💸",
            f"Envío a {contact['belotag']}",
            f"Hoy • {contact['country']}",
            f"-${st.session_state.amount_usdt:.2f} USDT",
        )
        if st.button("Hacer otra operación", type="primary", use_container_width=True, key="success_again"):
            st.session_state.screen = "SEND"
            st.rerun()

    elif st.session_state.screen == "VAULT" or st.session_state.screen == "PROTECTED":
        st.subheader("Reserva protegida")
        st.markdown(
            f"""
            <div class="belo-wallet-card">
                <div style="font-size:13px; opacity:.75;">Dinero protegido</div>
                <div style="font-size:34px; font-weight:800;">${st.session_state.vault_usdt:,.2f} USDT</div>
                <div style="font-size:12px; margin-top:8px;">Rendimiento estimado: 10% APY</div>
            </div>
            """,
            unsafe_allow_html=True,
        )
        if st.session_state.screen == "PROTECTED":
            st.success("Tus USDT están protegidos mientras verificas la operación.")
        if st.button("Volver al inicio", use_container_width=True, key="vault_back"):
            st.session_state.screen = "HOME"
            st.rerun()