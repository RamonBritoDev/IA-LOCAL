#!/bin/bash
# Script de início rápido - Quick Start

echo "=========================================="
echo " IA-LOCAL - Quick Start Guide"
echo "=========================================="
echo ""

cat << 'EOF'
📋 PASSO A PASSO:

1️⃣  INSTALAÇÃO INICIAL (primeira vez):
    ./scripts/init.sh

2️⃣  TESTAR SE ESTÁ FUNCIONANDO:
    ./scripts/test.sh

3️⃣  MONITORAR RECURSOS:
    ./scripts/monitor.sh

4️⃣  USAR O CHAT:
    ./examples/chat-example.sh
    # OU
    python3 examples/api-test.py

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📦 COMANDOS DOCKER ÚTEIS:

   # Iniciar
   docker-compose up -d

   # Parar
   docker-compose down

   # Ver logs
   docker-compose logs -f

   # Status
   docker-compose ps

   # Executar comando no container
   docker-compose exec ollama bash

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🔧 COMANDOS OLLAMA:

   # Listar modelos
   docker-compose exec ollama ollama list

   # Baixar modelo
   docker-compose exec ollama ollama pull gemma3n:e4b

   # Remover modelo
   docker-compose exec ollama ollama rm gemma3n:e4b

   # Chat interativo direto
   docker-compose exec -it ollama ollama run gemma3n:e4b

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🌐 API ENDPOINTS:

   http://localhost:11434/api/tags        # Listar modelos
   http://localhost:11434/api/generate    # Gerar texto
   http://localhost:11434/api/chat        # Chat

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📚 MAIS INFO:
   cat README.md

EOF

echo ""
echo "=========================================="
echo ""

# Verificar se já está rodando
if docker ps | grep -q ollama-gemma3n; then
    echo "✅ Ollama já está rodando!"
    echo ""
    echo "Próximos passos:"
    echo "  - Execute './scripts/test.sh' para validar"
    echo "  - Execute './examples/chat-example.sh' para conversar"
else
    echo "❌ Ollama não está rodando ainda."
    echo ""
    echo "Para começar, execute:"
    echo "  ./scripts/init.sh"
fi

echo ""
