#!/usr/bin/env python3
"""
Agente de Atendimento PetShop - Versão Simplificada
Usa Ollama diretamente com ferramentas customizadas
API REST + Webhook + WAHA Integration
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel
from typing import Optional
import requests
import json
import os
from datetime import datetime

# ============= CONFIGURAÇÃO =============
OLLAMA_URL = "http://localhost:11434"
MODEL = "gemma3:1b"
PROMPT_FILE = "/app/agent_prompt.txt"
WEBHOOK_URL = os.getenv("WEBHOOK_URL", "")
WAHA_BASE_URL = os.getenv("WAHA_BASE_URL", "http://waha:3000")
WAHA_API_KEY = os.getenv("WAHA_API_KEY", "secret_key_123")

# ... (tools remain the same)

# ============= WAHA INTEGRATION =============

def send_waha_message(chat_id: str, text: str, session: str = "default"):
    """Envia mensagem de resposta para o WAHA"""
    url = f"{WAHA_BASE_URL}/api/sendText"
    payload = {
        "chatId": chat_id,
        "text": text,
        "session": session
    }
    print(f"DEBUG: Sending to WAHA: {payload}")
    try:
        headers = {
            "Content-Type": "application/json",
            "X-Api-Key": WAHA_API_KEY
        }
        response = requests.post(url, json=payload, headers=headers, timeout=10)
        print(f"DEBUG: WAHA Response: {response.status_code} - {response.text}")
    except Exception as e:
        print(f"DEBUG: Error sending to WAHA: {e}")

TOOLS = {
    "listar_servicos": {
        "description": "Lista serviços disponíveis (banho, tosa, consulta)",
        "function": lambda: json.dumps({
            "banho": {"preço": "R$ 50-80", "duração": "1h"},
            "tosa": {"preço": "R$ 60-120", "duração": "1.5h"},
            "consulta_vet": {"preço": "R$ 150", "duração": "30min"},
            "vacina": {"preço": "R$ 80-120"}
        }, ensure_ascii=False)
    },
    "agendar": {
        "description": "Agenda um serviço",
        "function": lambda servico, data="próxima semana": 
            f"✅ {servico} agendado para {data}. Entraremos em contato."
    },
    "buscar_produtos": {
        "description": "Busca produtos por categoria",
        "function": lambda categoria="todos": json.dumps({
            "ração": ["Royal Canin", "Premier", "Golden"],
            "brinquedos": ["Bolinha", "Mordedor", "Corda"],
            "acessórios": ["Coleira", "Guia", "Caminha"]
        }.get(categoria, {"todos": "Use: ração, brinquedos, acessórios"}), ensure_ascii=False)
    },
    "info_raca": {
        "description": "Informações sobre raças",
        "function": lambda raca: {
            "golden": "Porte grande, dócil, exercícios diários",
            "shih-tzu": "Pequeno, pelo longo, tosa regular",
            "labrador": "Grande, energético, sociável"
        }.get(raca.lower(), "Consulte nosso veterinário!")
    }
}

# ============= CARREGAR PROMPT =============

def load_prompt():
    if os.path.exists(PROMPT_FILE):
        with open(PROMPT_FILE, 'r', encoding='utf-8') as f:
            return f.read()
    return """Você é atendente do PetShop "PetCare" 🐾
Seja atencioso, use emojis, pergunte o nome do pet.
Ajude com serviços, agendamentos e produtos."""

SYSTEM_PROMPT = load_prompt()

# ============= PROCESSADOR DE MENSAGENS =============

def call_ollama(prompt: str, system: str = None) -> str:
    """Chama Ollama API"""
    try:
        print(f"DEBUG: Calling Ollama with prompt length {len(prompt)}")
        response = requests.post(
            f"{OLLAMA_URL}/api/generate",
            json={
                "model": MODEL,
                "prompt": prompt,
                "system": system or SYSTEM_PROMPT,
                "stream": False,
                "options": {
                    "temperature": 0.7,
                    "num_predict": 500
                }
            },
            timeout=60
        )
        if response.status_code == 200:
            full_response = response.json().get("response", "Erro ao processar")
            print(f"DEBUG: Full response: {full_response[:100]}...")
            
            # Limpar resposta (pegar apenas Final Answer se existir)
            if "Final Answer:" in full_response:
                cleaned = full_response.split("Final Answer:")[-1].strip()
                print(f"DEBUG: Cleaned response: {cleaned[:100]}...")
                return cleaned
            
            return full_response
        return "Erro na API Ollama"
    except Exception as e:
        print(f"DEBUG: Error calling Ollama: {e}")
        return f"Erro: {str(e)}"

def process_message(message: str) -> str:
    """Processa mensagem com contexto de ferramentas"""
    
    # Detectar intenções e chamar ferramentas
    msg_lower = message.lower()
    
    # Listar serviços
    if any(word in msg_lower for word in ["serviço", "preço", "quanto custa", "valores"]):
        servicos = TOOLS["listar_servicos"]["function"]()
        context = f"Serviços disponíveis:\n{servicos}\n\nPergunta do cliente: {message}"
        return call_ollama(context)
    
    # Agendar
    if any(word in msg_lower for word in ["agendar", "marcar", "horário", "disponível"]):
        if "banho" in msg_lower:
            agendamento = TOOLS["agendar"]["function"]("banho")
        elif "tosa" in msg_lower:
            agendamento = TOOLS["agendar"]["function"]("tosa")
        else:
            agendamento = "Para agendar, me diga qual serviço: banho ou tosa?"
        
        context = f"{agendamento}\n\nResponda de forma amigável ao cliente sobre este agendamento."
        return call_ollama(context)
    
    # Produtos
    if any(word in msg_lower for word in ["produto", "ração", "brinquedo", "comprar"]):
        produtos = TOOLS["buscar_produtos"]["function"]()
        context = f"Produtos:\n{produtos}\n\nPergunta: {message}"
        return call_ollama(context)
    
    # Resposta normal
    return call_ollama(message)

# ============= WAHA INTEGRATION =============

def send_waha_message(chat_id: str, text: str, session: str = "default"):
    """Envia mensagem de resposta para o WAHA"""
    url = f"{WAHA_BASE_URL}/api/sendText"
    payload = {
        "chatId": chat_id,
        "text": text,
        "session": session
    }
    print(f"DEBUG: Sending to WAHA: {payload}")
    try:
        # Tentar enviar sem auth primeiro (se estiver desabilitada) ou adicionar headers se necessário
        headers = {"Content-Type": "application/json"}
        response = requests.post(url, json=payload, headers=headers, timeout=10)
        print(f"DEBUG: WAHA Response: {response.status_code} - {response.text}")
    except Exception as e:
        print(f"DEBUG: Error sending to WAHA: {e}")

# ============= FASTAPI =============

app = FastAPI(title="PetShop Agent API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)

# Modelos
class ChatRequest(BaseModel):
    message: Optional[str] = None
    text: Optional[str] = None  # Suporte para WAHA
    user_id: str = "default"
    chatId: Optional[str] = None # Suporte para WAHA
    session: Optional[str] = None

    def get_message(self):
        return self.text or self.message

    def get_user_id(self):
        return self.chatId or self.user_id

class ChatResponse(BaseModel):
    response: str
    timestamp: str

# Webhook
def send_webhook(data: dict):
    if WEBHOOK_URL:
        try:
            requests.post(WEBHOOK_URL, json=data, timeout=5)
        except:
            pass

# ============= ENDPOINTS =============

@app.get("/")
def root():
    return {
        "service": "PetShop Agent API",
        "status": "running",
        "model": MODEL,
        "endpoints": ["/chat", "/reload-prompt", "/tools", "/health"]
    }

@app.post("/chat", response_model=ChatResponse)
async def chat(request: ChatRequest):
    """Conversar com o agente"""
    try:
        user_msg = request.get_message()
        user_id = request.get_user_id()
        
        if not user_msg:
            raise HTTPException(status_code=400, detail="Message/text field required")

        response_text = process_message(user_msg)
        
        # Se tiver chatId, enviar resposta via WAHA API
        if request.chatId:
            send_waha_message(request.chatId, response_text, request.session or "default")
        
        # Webhook genérico (para logs ou outros sistemas)
        send_webhook({
            "user_id": user_id,
            "message": user_msg,
            "response": response_text,
            "timestamp": datetime.now().isoformat()
        })
        
        return ChatResponse(
            response=response_text,
            timestamp=datetime.now().isoformat()
        )
    except Exception as e:
        print(f"ERROR: {e}")
        raise HTTPException(status_code=500, detail=str(e))

@app.post("/reload-prompt")
async def reload_prompt():
    """Recarrega o prompt"""
    global SYSTEM_PROMPT
    try:
        SYSTEM_PROMPT = load_prompt()
        return {"status": "prompt reloaded", "file": PROMPT_FILE}
    except Exception as e:
        raise HTTPException(status_code=500, detail=str(e))

@app.get("/tools")
async def list_tools():
    """Lista ferramentas"""
    return {
        "tools": [
            {"name": name, "description": tool["description"]}
            for name, tool in TOOLS.items()
        ]
    }

@app.get("/health")
async def health():
    """Health check"""
    try:
        # Testar Ollama
        r = requests.get(f"{OLLAMA_URL}/api/tags", timeout=5)
        ollama_ok = r.status_code == 200
    except:
        ollama_ok = False
    
    return {
        "status": "healthy" if ollama_ok else "ollama_down",
        "ollama": OLLAMA_URL,
        "model": MODEL,
        "ollama_connected": ollama_ok
    }

# ============= EXECUTAR =============

if __name__ == "__main__":
    import uvicorn
    print("🐾 PetShop Agent API iniciando...")
    print(f"📝 Prompt: {PROMPT_FILE}")
    print(f"🔗 Webhook: {WEBHOOK_URL or 'não configurado'}")
    print(f"🤖 Modelo: {MODEL}")
    uvicorn.run(app, host="0.0.0.0", port=8000)
