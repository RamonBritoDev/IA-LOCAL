#!/bin/bash
# Script de inicialização do projeto IA-LOCAL
# Raspberry Pi 4 - Arch Linux ARM - Ollama Gemma 3N

set -e

echo "=========================================="
echo "  IA-LOCAL - Inicialização"
echo "  Raspberry Pi 4 + Arch Linux ARM"
echo "=========================================="
echo ""

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Função para log
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar se está rodando no diretório correto
if [ ! -f "docker-compose.yml" ]; then
    log_error "docker-compose.yml não encontrado. Execute este script na raiz do projeto."
    exit 1
fi

# Verificar se Docker está instalado
log_info "Verificando Docker..."
if ! command -v docker &> /dev/null; then
    log_error "Docker não está instalado. Por favor, instale o Docker primeiro."
    exit 1
fi

# Verificar se docker-compose está instalado
log_info "Verificando docker-compose..."
if ! command -v docker-compose &> /dev/null; then
    log_error "docker-compose não está instalado. Por favor, instale o docker-compose primeiro."
    exit 1
fi

# Verificar se o Docker daemon está rodando
log_info "Verificando Docker daemon..."
if ! docker ps &> /dev/null; then
    log_error "Docker daemon não está rodando. Por favor, inicie o Docker primeiro."
    exit 1
fi

# Criar arquivo .env se não existir
if [ ! -f ".env" ]; then
    log_info "Criando arquivo .env a partir do .env.example..."
    cp .env.example .env
    log_warn "Por favor, revise o arquivo .env antes de prosseguir."
fi

# Exibir informações do sistema
log_info "Informações do sistema:"
echo "  - Kernel: $(uname -r)"
echo "  - Arquitetura: $(uname -m)"
echo "  - Memória Total: $(free -h | awk '/^Mem:/ {print $2}')"
echo "  - Memória Disponível: $(free -h | awk '/^Mem:/ {print $7}')"
echo ""

# Avisar sobre requisitos de memória
TOTAL_MEM=$(free -m | awk '/^Mem:/ {print $2}')
if [ "$TOTAL_MEM" -lt 3500 ]; then
    log_warn "Memória total menor que 3.5GB. O desempenho pode ser limitado."
fi

# Construir imagem Docker
log_info "Construindo imagem Docker (isso pode levar alguns minutos)..."
docker-compose build --progress=plain

# Iniciar serviços
log_info "Iniciando serviços Docker..."
docker-compose up -d

# Aguardar o Ollama ficar pronto
log_info "Aguardando Ollama inicializar..."
sleep 10

# Verificar se o container está rodando
if docker-compose ps | grep -q "Up"; then
    log_info "Container Ollama está rodando!"
else
    log_error "Falha ao iniciar container. Verificando logs..."
    docker-compose logs
    exit 1
fi

# Fazer pull do modelo Gemma 3N
log_info "Baixando modelo Gemma 3N (gemma3n:e4b)..."
log_warn "Este processo pode levar vários minutos dependendo da conexão de internet."
docker-compose exec -T ollama ollama pull gemma3n:e4b

# Verificar se o modelo foi baixado com sucesso
log_info "Verificando modelos instalados..."
docker-compose exec -T ollama ollama list

echo ""
log_info "=========================================="
log_info "  Inicialização concluída com sucesso!"
log_info "=========================================="
echo ""
echo "O Ollama está rodando em: http://localhost:11434"
echo "Modelo carregado: gemma3n:e4b"
echo ""
echo "Próximos passos:"
echo "  1. Execute './scripts/test.sh' para testar a API"
echo "  2. Execute './scripts/monitor.sh' para monitorar recursos"
echo "  3. Veja exemplos em './examples/'"
echo ""
