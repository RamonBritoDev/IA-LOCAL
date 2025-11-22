#!/bin/bash
# Exemplo de chat interativo com Gemma 3N via API Ollama

# Cores
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=========================================="
echo "  Chat Interativo - Gemma 3N"
echo "  Digite 'sair' para encerrar"
echo "=========================================="
echo ""

# URL da API
API_URL="http://localhost:11434/api/generate"
MODEL="gemma3n:e4b"

# Loop de chat
while true; do
    # Ler input do usuário
    echo -e "${GREEN}Você:${NC} "
    read -r USER_INPUT
    
    # Verificar se quer sair
    if [ "$USER_INPUT" = "sair" ] || [ "$USER_INPUT" = "exit" ]; then
        echo "Encerrando chat..."
        break
    fi
    
    # Verificar se input não está vazio
    if [ -z "$USER_INPUT" ]; then
        continue
    fi
    
    # Fazer requisição à API
    echo -e "${BLUE}Gemma 3N:${NC} "
    
    curl -s "$API_URL" -d "{
      \"model\": \"$MODEL\",
      \"prompt\": \"$USER_INPUT\",
      \"stream\": true
    }" | while IFS= read -r line; do
        # Extrair resposta do JSON
        RESPONSE=$(echo "$line" | python3 -c "import sys, json; print(json.load(sys.stdin).get('response', ''), end='')" 2>/dev/null || echo "")
        echo -n "$RESPONSE"
    done
    
    echo ""
    echo ""
done

echo ""
echo "Chat encerrado. Até logo!"
