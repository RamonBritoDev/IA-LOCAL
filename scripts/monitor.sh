#!/bin/bash
# Script de monitoramento de recursos
# Monitora CPU, RAM e temperatura do Raspberry Pi

# Cores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo "=========================================="
echo "  IA-LOCAL - Monitor de Recursos"
echo "  Pressione Ctrl+C para sair"
echo "=========================================="
echo ""

# Função para obter temperatura (Raspberry Pi)
get_temp() {
    if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
        TEMP=$(cat /sys/class/thermal/thermal_zone0/temp)
        TEMP_C=$((TEMP/1000))
        echo "${TEMP_C}°C"
    else
        echo "N/A"
    fi
}

# Função para obter cor baseada em temperatura
get_temp_color() {
    TEMP=$1
    if [ "$TEMP" -gt 70 ]; then
        echo "$RED"
    elif [ "$TEMP" -gt 60 ]; then
        echo "$YELLOW"
    else
        echo "$GREEN"
    fi
}

# Loop de monitoramento
while true; do
    clear
    echo -e "${CYAN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║        IA-LOCAL - Monitor de Recursos em Tempo Real       ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    # Timestamp
    echo -e "${BLUE}⏰ Timestamp:${NC} $(date '+%Y-%m-%d %H:%M:%S')"
    echo ""
    
    # Temperatura
    TEMP_STR=$(get_temp)
    TEMP_NUM=$(echo $TEMP_STR | grep -o '[0-9]*' | head -1)
    if [ -n "$TEMP_NUM" ]; then
        TEMP_COLOR=$(get_temp_color $TEMP_NUM)
        echo -e "${BLUE}🌡️  Temperatura:${NC} ${TEMP_COLOR}${TEMP_STR}${NC}"
    fi
    echo ""
    
    # Memória do sistema
    echo -e "${BLUE}💾 Memória do Sistema:${NC}"
    free -h | awk 'NR==1{print "     "$0} NR==2{printf "     Total: %s | Usado: %s | Livre: %s | Disponível: %s\n", $2, $3, $4, $7}'
    echo ""
    
    # CPU do sistema
    echo -e "${BLUE}⚡ CPU do Sistema:${NC}"
    top -bn1 | grep "Cpu(s)" | sed "s/.*, *\([0-9.]*\)%* id.*/\1/" | awk '{printf "     Uso: %.1f%%\n", 100 - $1}'
    echo ""
    
    # Stats do Docker container
    echo -e "${BLUE}🐋 Container Ollama:${NC}"
    if docker ps | grep -q ollama-gemma3n; then
        docker stats --no-stream --format "     Container: {{.Name}}\n     CPU: {{.CPUPerc}}\n     Memória: {{.MemUsage}}\n     Memória %: {{.MemPerc}}\n     I/O Net: {{.NetIO}}\n     I/O Block: {{.BlockIO}}" ollama-gemma3n
    else
        echo -e "     ${RED}Container não está rodando${NC}"
    fi
    echo ""
    
    # Logs recentes (últimas 5 linhas)
    echo -e "${BLUE}📋 Logs Recentes:${NC}"
    docker logs --tail 5 ollama-gemma3n 2>&1 | sed 's/^/     /'
    echo ""
    
    echo -e "${CYAN}────────────────────────────────────────────────────────────${NC}"
    echo -e "Atualização a cada 3 segundos... (Ctrl+C para sair)"
    
    sleep 3
done
