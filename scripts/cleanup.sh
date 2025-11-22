#!/bin/bash
# Script rápido de limpeza

echo "Limpando containers e volumes..."

# Parar containers
docker-compose down

# Remover volumes (CUIDADO: isso apaga os modelos baixados)
read -p "Deseja remover os volumes (modelos serão apagados)? (s/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
    docker-compose down -v
    echo "Volumes removidos."
else
    echo "Volumes preservados."
fi

# Remover imagens
read -p "Deseja remover as imagens Docker? (s/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Ss]$ ]]; then
    docker rmi ia-local/ollama-gemma3n:latest
    echo "Imagens removidas."
else
    echo "Imagens preservadas."
fi

echo "Limpeza concluída!"
