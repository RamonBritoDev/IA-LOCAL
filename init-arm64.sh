#!/bin/bash
# Script de inicialização ARM64 - Arch Linux ARM emulado
# Raspberry Pi 4 via QEMU + Docker

set -e

echo "=========================================="
echo "  IA-LOCAL - Inicialização ARM64"
echo "  🍓 Arch Linux ARM (oficial)"
echo "  🔧 Emulado via QEMU em x86_64"
echo "=========================================="
echo ""

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() { echo -e "${GREEN}[INFO]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[WARN]${NC} $1"; }
log_error() { echo -e "${RED}[ERROR]${NC} $1"; }

# Verificações
[ ! -f "docker-compose.yml" ] && log_error "Execute na raiz do projeto" && exit 1
command -v docker &> /dev/null || { log_error "Docker não instalado"; exit 1; }
command -v docker-compose &> /dev/null || { log_error "docker-compose não instalado"; exit 1; }

ARCH=$(uname -m)
log_info "Arquitetura HOST: $ARCH"

if [ "$ARCH" = "x86_64" ]; then
    log_warn "⚠️  Será usado QEMU para emular ARM64"
    log_warn "⚠️  Build pode levar 30-60 minutos!"
fi

# Configurar QEMU
log_info "Configurando QEMU..."
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes > /dev/null 2>&1
log_info "QEMU configurado! ✅"

# Informações
log_info "Sistema HOST:"
echo "  - Kernel: $(uname -r)"
echo "  - Arch: $(uname -m)"
echo "  - RAM: $(free -h | awk '/^Mem:/ {print $2}')"
echo ""
log_info "Container (emulado):"
echo "  - Distro: Arch Linux ARM"
echo "  - Arch: aarch64 (ARM64)"
echo "  - Source: archlinuxarm.org"
echo ""

# Build
log_warn "⏱️  Build ARM64 vai demorar muito! (20-60 min)"
log_info "Iniciando build..."
docker-compose build

# Start
log_info "Iniciando container..."
docker-compose up -d
sleep 15

# Verificar
if docker-compose ps | grep -q "Up"; then
    log_info "Container rodando! ✅"
    
    # Verificar arquitetura
    CONT_ARCH=$(docker-compose exec -T ollama uname -m 2>/dev/null || echo "error")
    log_info "Arquitetura do container: $CONT_ARCH"
    
    if [ "$CONT_ARCH" = "aarch64" ]; then
        echo -e "${GREEN}✅ SUCCESS! Arch Linux ARM rodando!${NC}"
    fi
else
    log_error "Container falhou"
    docker-compose logs
    exit 1
fi

# Download modelo
log_info "Baixando modelo Gemma 3N..."
docker-compose exec -T ollama ollama pull gemma3n:e4b

# Lista modelos
log_info "Modelos instalados:"
docker-compose exec -T ollama ollama list

echo ""
echo -e "${GREEN}=========================================="
echo "  🎉 Emulação ARM64 concluída!"
echo "==========================================${NC}"
echo ""
echo "✅ Arch Linux ARM rodando (via archlinuxarm.org)"
echo "✅ Ollama + Gemma 3N prontos"
echo "🌐 API: http://localhost:11434"
echo ""
echo "⚠️  Respostas serão lentas (emulação)"
echo ""
echo "Próximos passos:"
echo "  ./scripts/test.sh"
echo "  ./scripts/monitor.sh"
echo ""
