# 🐾 PetShop Agent - Guia de Uso

## 🚀 O que foi criado

Agente de atendimento PetShop completo rodando **dentro do container** Ollama:

- **LangChain Agent** com ferramentas customizadas
- **API REST** na porta 8000
- **Webhook** para notificações
- **Prompt customizável** via arquivo
- **Tools**: Listar serviços, agendar, buscar produtos, info pets

## 📡 API Endpoints

### 1. Chat com o Agente
```bash
curl -X POST http://localhost:8000/chat \
  -H "Content-Type: application/json" \
  -d '{
    "message": "Olá! Preciso agendar um banho para meu cachorro",
    "user_id": "cliente123"
  }'
```

**Resposta:**
```json
{
  "response": "Olá! 🐾 Claro! Temos serviço de banho...",
  "timestamp": "2025-11-22T01:45:00"
}
```

### 2. Listar Ferramentas
```bash
curl http://localhost:8000/tools
```

### 3. Recarregar Prompt
```bash
curl -X POST http://localhost:8000/reload-prompt
```

### 4. Health Check
```bash
curl http://localhost:8000/health
```

## 🎨 Customizar o Agente

Edite o arquivo `agent_prompt.txt`:

```bash
# No HOST
nano agent_prompt.txt

# Recarregar sem reiniciar container
curl -X POST http://localhost:8000/reload-prompt
```

## 🪝 Configurar Webhook

No `.env` ou docker-compose:
```bash
WEBHOOK_URL=https://seu-sistema.com/webhook
```

O webhook receberá:
```json
{
  "user_id": "cliente123",
  "message": "mensagem do usuário",
  "response": "resposta do agente",
  "timestamp": "2025-11-22T01:45:00"
}
```

## 🏗️ Build e Run

```bash
# Build
docker-compose build

# Iniciar
docker-compose up -d

# Ver logs
docker-compose logs -f

# Testar
curl http://localhost:8000/health
```

## 🛠️ Ferramentas Disponíveis

1. **ListarServiços** - Preços de banho, tosa, consulta
2. **AgendarServiço** - Agenda serviço para o pet
3. **BuscarProdutos** - Lista produtos por categoria
4. **InformaçõesPet** - Info sobre raças e cuidados

## 💡 Exemplos de Uso

### Integração com Sistema Externo
```python
import requests

def enviar_mensagem(texto):
    response = requests.post("http://localhost:8000/chat", json={
        "message": texto,
        "user_id": "sistema_crm"
    })
    return response.json()["response"]

# Usar
resposta = enviar_mensagem("Quanto custa tosa?")
print(resposta)
```

### Webhook Handler (seu sistema)
```python
from fastapi import FastAPI

app = FastAPI()

@app.post("/webhook")
async def receber_webhook(data: dict):
    # Salvar no banco, enviar notificação, etc
    print(f"Conversa: {data['user_id']}")
    print(f"Resposta: {data['response']}")
    return {"status": "ok"}
```

## 🔧 Estrutura de Arquivos

```
IA-LOCAL/
├── petshop_agent.py       # Código principal
├── agent_prompt.txt        # Prompt customizável
├── agent_requirements.txt  # Dependências
├── start-agent.sh         # Script de inicialização
├── Dockerfile             # Build do container
└── docker-compose.yml     # Orquestração
```

## 📊 Monitoramento

```bash
# Ver status
docker-compose ps

# Logs do agente
docker-compose logs ollama | grep "Agent"

# Testar API
curl http://localhost:8000/
```

## 🎯 Próximos Passos

1. ✅ Testar conversa básica
2. ✅ Customizar prompt
3. ⚙️ Configurar webhook
4. 🚀 Integrar com seu sistema
5. 📱 Conectar WhatsApp/Telegram

---

**Portas:**
- `11434` - Ollama API
- `8000` - PetShop Agent API

**Pronto para usar!** 🐶🐱
