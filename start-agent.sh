#!/bin/bash
# Script para iniciar Ollama + Agente PetShop

echo "🍓 Iniciando Raspberry Pi com Agente PetShop..."

# Iniciar Ollama em background
echo "📦 Iniciando Ollama..."
su - ollama -c "ollama serve" &
OLLAMA_PID=$!
echo "   Ollama PID: $OLLAMA_PID"

# Aguardar Ollama iniciar
sleep 10

# Garantir que o modelo existe
echo "📥 Baixando modelo gemma3:1b..."
su - ollama -c "ollama pull gemma3:1b"

# Instalar dependências Python (se necessário)
if [ ! -d "/home/ollama/.local/lib/python3.*/site-packages/langchain" ]; then
    echo "📚 Instalando dependências do agente..."
    pip install --break-system-packages -r /app/agent_requirements.txt
fi

# Iniciar Agente API
echo "🤖 Iniciando PetShop Agent..."
cd /app
su - ollama -c "cd /app && python3 petshop_agent.py" &
AGENT_PID=$!
echo "   Agent PID: $AGENT_PID"

echo ""
echo "✅ Serviços iniciados!"
echo "   - Ollama: :11434 (PID $OLLAMA_PID)"  
echo "   - Agent API: :8000 (PID $AGENT_PID)"
echo ""
echo "📝 Prompt: /app/agent_prompt.txt"
echo "🔗 Webhook: ${WEBHOOK_URL:-não configurado}"
echo ""
echo "🐾 PetShop Agent pronto!"

# Manter container rodando
wait
