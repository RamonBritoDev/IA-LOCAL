#!/bin/bash
# Script para iniciar Ollama e WhatsApp API juntos
# Simula Raspberry Pi completo

echo "🍓 Iniciando Raspberry Pi simulado..."
echo ""

# Iniciar Ollama em background como usuário ollama
echo "📦 Iniciando Ollama..."
su - ollama -c "ollama serve" &
OLLAMA_PID=$!
echo "   PID: $OLLAMA_PID"

# Aguardar Ollama iniciar
sleep 5

# Iniciar WhatsApp API em background
echo "💬 Iniciando WhatsApp API..."
cd /home/ollama/whatsapp
su - ollama -c "cd /home/ollama/whatsapp && node server.js" &
WHATSAPP_PID=$!
echo "   PID: $WHATSAPP_PID"

echo ""
echo "✅ Serviços iniciados!"
echo "   - Ollama: :11434 (PID $OLLAMA_PID)"
echo "   - WhatsApp API: :8002 (PID $WHATSAPP_PID)"
echo ""
echo "🍓 Simulando Raspberry Pi 4 completo"

# Manter container rodando
wait
