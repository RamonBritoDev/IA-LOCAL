#!/bin/bash
# Script de testes do projeto IA-LOCAL
# Valida funcionamento do Ollama e modelo Gemma 3N

set -e

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_test() {
    echo -e "${BLUE}[TEST]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[✓]${NC} $1"
}

log_error() {
    echo -e "${RED}[✗]${NC} $1"
}

echo "=========================================="
echo "  IA-LOCAL - Testes de Validação"
echo "=========================================="
echo ""

# Teste 1: Verificar se container está rodando
log_test "Verificando status do container..."
if docker-compose ps | grep -q "Up"; then
    log_success "Container está rodando"
else
    log_error "Container não está rodando"
    exit 1
fi

# Teste 2: Verificar health do serviço
log_test "Verificando health check..."
HEALTH=$(docker inspect --format='{{.State.Health.Status}}' ollama-gemma3n 2>/dev/null || echo "no health check")
if [ "$HEALTH" = "healthy" ] || [ "$HEALTH" = "no health check" ]; then
    log_success "Serviço saudável"
else
    log_error "Serviço não saudável: $HEALTH"
fi

# Teste 3: Testar conectividade com API
log_test "Testando conectividade com API Ollama..."
if curl -s -f http://localhost:11434/api/tags > /dev/null; then
    log_success "API Ollama respondendo"
else
    log_error "API Ollama não está respondendo"
    exit 1
fi

# Teste 4: Listar modelos instalados
log_test "Verificando modelos instalados..."
MODELS=$(curl -s http://localhost:11434/api/tags | grep -o '"name"' | wc -l)
if [ "$MODELS" -gt 0 ]; then
    log_success "Modelos encontrados: $MODELS"
    curl -s http://localhost:11434/api/tags | python3 -m json.tool 2>/dev/null || curl -s http://localhost:11434/api/tags
else
    log_error "Nenhum modelo encontrado"
    exit 1
fi

# Teste 5: Teste de inferência simples
log_test "Executando teste de inferência..."
PROMPT="Responda apenas 'OK' se você está funcionando corretamente."

RESPONSE=$(curl -s http://localhost:11434/api/generate -d "{
  \"model\": \"gemma3n:e4b\",
  \"prompt\": \"$PROMPT\",
  \"stream\": false,
  \"options\": {
    \"temperature\": 0.7,
    \"num_predict\": 10
  }
}" | python3 -c "import sys, json; print(json.load(sys.stdin).get('response', ''))" 2>/dev/null || echo "")

if [ -n "$RESPONSE" ]; then
    log_success "Inferência funcionando!"
    echo "  Resposta: $RESPONSE"
else
    log_error "Falha na inferência"
    exit 1
fi

# Teste 6: Verificar uso de memória
log_test "Verificando uso de memória do container..."
MEM_USAGE=$(docker stats --no-stream --format "{{.MemUsage}}" ollama-gemma3n)
log_success "Uso de memória: $MEM_USAGE"

# Teste 7: Verificar uso de CPU
log_test "Verificando uso de CPU do container..."
CPU_USAGE=$(docker stats --no-stream --format "{{.CPUPerc}}" ollama-gemma3n)
log_success "Uso de CPU: $CPU_USAGE"

echo ""
log_success "=========================================="
log_success "  Todos os testes passaram com sucesso!"
log_success "=========================================="
echo ""
echo "Sistema operacional e pronto para uso!"
echo "Acesse a API em: http://localhost:11434"
echo ""
