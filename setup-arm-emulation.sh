#!/bin/bash
# Script para configurar emulação ARM64 no Docker
# Simula Raspberry Pi ARM64 em sistema x86_64

set -e

echo "=========================================="
echo "  Configurando Emulação ARM64"
echo "  Raspberry Pi 4 Simulation"
echo "=========================================="
echo ""

# Cores
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar se Docker está instalado
if ! command -v docker &> /dev/null; then
    log_error "Docker não está instalado!"
    exit 1
fi

# Verificar arquitetura do sistema
ARCH=$(uname -m)
log_info "Arquitetura do sistema: $ARCH"

if [ "$ARCH" != "x86_64" ] && [ "$ARCH" != "amd64" ]; then
    log_warn "Sistema não é x86_64. Emulação pode não ser necessária."
fi

# Instalar QEMU para emulação multi-arquitetura
log_info "Verificando QEMU..."
if ! docker run --rm --privileged multiarch/qemu-user-static --version &> /dev/null; then
    log_info "Instalando QEMU user static para emulação ARM64..."
    docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
    log_info "QEMU instalado com sucesso!"
else
    log_info "QEMU já está instalado!"
fi

# Configurar Docker buildx
log_info "Configurando Docker buildx..."

# Verificar se buildx existe
if ! docker buildx version &> /dev/null; then
    log_error "Docker buildx não está disponível. Atualize o Docker para versão recente."
    exit 1
fi

# Criar builder multi-plataforma se não existir
if ! docker buildx ls | grep -q "raspi-builder"; then
    log_info "Criando builder multi-plataforma 'raspi-builder'..."
    docker buildx create --name raspi-builder --driver docker-container --bootstrap
    log_info "Builder criado!"
else
    log_info "Builder 'raspi-builder' já existe!"
fi

# Ativar o builder
log_info "Ativando builder raspi-builder..."
docker buildx use raspi-builder

# Verificar plataformas suportadas
log_info "Plataformas suportadas pelo builder:"
docker buildx inspect --bootstrap | grep Platforms

echo ""
log_info "=========================================="
log_info "  Emulação ARM64 configurada!"
log_info "=========================================="
echo ""
echo "Agora você pode fazer build para ARM64:"
echo "  docker buildx build --platform linux/arm64 -t ia-local/ollama-gemma3n:arm64 ."
echo ""
echo "Ou use o docker-compose normalmente (já configurado para ARM64):"
echo "  docker-compose build"
echo "  docker-compose up -d"
echo ""
log_warn "IMPORTANTE: Build ARM64 em x86_64 será MAIS LENTO devido à emulação QEMU!"
echo ""
