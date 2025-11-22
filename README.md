# 🚀 IA-LOCAL - Raspberry Pi 4 + Gemma 3N

Projeto para executar o modelo de IA **Gemma 3N** (gemma3n:e4b) localmente em um **Raspberry Pi 4** de 4GB usando **Arch Linux ARM** e **Docker**.

## 📋 Índice

- [Requisitos](#-requisitos)
- [Arquitetura](#-arquitetura)
- [Instalação](#-instalação)
- [Uso](#-uso)
- [Monitoramento](#-monitoramento)
- [Exemplos](#-exemplos)
- [Troubleshooting](#-troubleshooting)
- [Limitações](#-limitações)

## 🔧 Requisitos

### Hardware
- **Raspberry Pi 4** com 4GB de RAM (mínimo)
- **Cartão SD** com pelo menos 32GB
- **Conexão de internet** estável (para download do modelo ~2-3GB)
- **Refrigeração adequada** (recomendado: cooler ou dissipador)

### Software
- **Arch Linux ARM** instalado no Raspberry Pi
- **Docker** versão 20.10 ou superior
- **docker-compose** versão 1.29 ou superior
- **curl** e **bash**

### Instalação do Docker no Arch Linux ARM

```bash
# Instalar Docker
sudo pacman -S docker docker-compose

# Habilitar e iniciar o serviço
sudo systemctl enable docker
sudo systemctl start docker

# Adicionar usuário ao grupo docker
sudo usermod -aG docker $USER

# Relogar para aplicar mudanças
```

## 🏗️ Arquitetura

```
┌─────────────────────────────────────┐
│    Raspberry Pi 4 (4GB RAM)         │
│                                     │
│  ┌──────────────────────────────┐  │
│  │  Arch Linux ARM (aarch64)     │  │
│  │                              │  │
│  │  ┌────────────────────────┐  │  │
│  │  │  Docker Container      │  │  │
│  │  │                        │  │  │
│  │  │  ┌──────────────────┐  │  │  │
│  │  │  │  Ollama          │  │  │  │
│  │  │  │                  │  │  │  │
│  │  │  │  Gemma 3N (e4b)  │  │  │  │
│  │  │  └──────────────────┘  │  │  │
│  │  │                        │  │  │
│  │  │  API: :11434           │  │  │
│  │  └────────────────────────┘  │  │
│  └──────────────────────────────┘  │
└─────────────────────────────────────┘
```

## 📦 Instalação

### 1. Clone o repositório

```bash
git clone <repository-url>
cd IA-LOCAL
```

### 2. Configure as variáveis de ambiente

```bash
cp .env.example .env
# Edite .env se necessário
```

### 3. Execute o script de inicialização

```bash
chmod +x scripts/*.sh
chmod +x examples/*.sh
./scripts/init.sh
```

O script irá:
- ✅ Verificar dependências
- ✅ Construir a imagem Docker
- ✅ Iniciar o container
- ✅ Baixar o modelo Gemma 3N (e4b)

> ⚠️ **Nota**: O download do modelo pode levar de 10 a 30 minutos dependendo da sua conexão de internet.

## 🎯 Uso

### Iniciar os serviços

```bash
docker-compose up -d
```

### Parar os serviços

```bash
docker-compose down
```

### Ver logs

```bash
docker-compose logs -f
```

### Testar a API

```bash
./scripts/test.sh
```

### Chat interativo (bash)

```bash
./examples/chat-example.sh
```

### API com Python

```bash
python3 examples/api-test.py
```

## 📊 Monitoramento

Execute o script de monitoramento para acompanhar recursos em tempo real:

```bash
./scripts/monitor.sh
```

O monitor exibe:
- 🌡️ Temperatura do Raspberry Pi
- 💾 Uso de memória RAM
- ⚡ Uso de CPU
- 🐋 Estatísticas do container Docker
- 📋 Logs recentes

## 💡 Exemplos

### Exemplo 1: Requisição cURL simples

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "gemma3n:e4b",
  "prompt": "Explique o que é inteligência artificial em uma frase.",
  "stream": false
}'
```

### Exemplo 2: Requisição com streaming

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "gemma3n:e4b",
  "prompt": "Conte uma história curta sobre robôs.",
  "stream": true
}'
```

### Exemplo 3: Listar modelos disponíveis

```bash
curl http://localhost:11434/api/tags
```

### Exemplo 4: Chat via API Python

```python
import requests

API_URL = "http://localhost:11434/api/generate"

response = requests.post(API_URL, json={
    "model": "gemma3n:e4b",
    "prompt": "Olá! Como você pode me ajudar?",
    "stream": False
})

print(response.json()['response'])
```

## 🔍 Troubleshooting

### Container não inicia

```bash
# Verificar logs
docker-compose logs

# Verificar recursos disponíveis
free -h

# Reiniciar Docker
sudo systemctl restart docker
docker-compose up -d
```

### Modelo não foi baixado

```bash
# Baixar manualmente
docker-compose exec ollama ollama pull gemma3n:e4b

# Listar modelos
docker-compose exec ollama ollama list
```

### Erro de memória insuficiente

```bash
# Verificar uso de memória
docker stats ollama-gemma3n

# Ajustar limites no docker-compose.yml
# mem_limit: 3500m  # Reduzir se necessário
```

### Temperatura alta

- Verifique se o Raspberry Pi tem refrigeração adequada
- Considere adicionar um cooler
- Monitore temperatura com: `watch -n 1 vcgencmd measure_temp`
- Limite pode estar em: `/sys/class/thermal/thermal_zone0/temp`

### API não responde

```bash
# Verificar se o container está rodando
docker ps

# Verificar se a porta está acessível
curl http://localhost:11434/api/tags

# Testar dentro do container
docker-compose exec ollama curl http://localhost:11434/api/tags
```

## ⚠️ Limitações

### Hardware
- **Memória**: 4GB é o mínimo. Performance pode ser limitada.
- **CPU**: Inferência será lenta comparada a GPUs.
- **Temperatura**: Monitoramento constante é recomendado.

### Performance
- **Tempo de resposta**: Espere 10-60 segundos por resposta (dependendo do prompt)
- **Contexto**: Limitado a 2048 tokens por padrão
- **Modelos**: Apenas modelos quantizados (4-bit) como `gemma3n:e4b`

### Modelo
- **Versão**: `gemma3n:e4b` é uma versão quantizada (4-bit)
- **Precisão**: Menor que versões completas, mas cabe na memória
- **Capacidade**: Limitada comparada a modelos maiores

## 📁 Estrutura do Projeto

```
IA-LOCAL/
├── Dockerfile              # Imagem Docker com Arch Linux ARM
├── docker-compose.yml      # Orquestração dos serviços
├── .dockerignore          # Arquivos ignorados no build
├── .env.example           # Exemplo de variáveis de ambiente
├── ollama-config.json     # Configurações do Ollama
├── README.md              # Este arquivo
├── scripts/
│   ├── init.sh           # Script de inicialização
│   ├── test.sh           # Script de testes
│   └── monitor.sh        # Script de monitoramento
└── examples/
    ├── chat-example.sh   # Chat interativo em bash
    └── api-test.py       # Testes com Python
```

## 🔗 Recursos Úteis

- [Ollama Documentation](https://github.com/ollama/ollama)
- [Gemma Models](https://ai.google.dev/gemma)
- [Arch Linux ARM](https://archlinuxarm.org/)
- [Docker Documentation](https://docs.docker.com/)

## 📝 Notas

- **Primeiro uso**: O download do modelo demora. Seja paciente.
- **Monitoramento**: Sempre monitore temperatura e memória.
- **Backups**: Faça backup do volume Docker periodicamente.
- **Updates**: Mantenha Docker e Ollama atualizados.

## 🤝 Contribuindo

Sinta-se livre para contribuir com melhorias, otimizações ou correções!

## 📄 Licença

Este projeto é disponibilizado como exemplo educacional.

---

**Desenvolvido para Raspberry Pi 4 + Arch Linux ARM + Docker + Ollama + Gemma 3N**

*Última atualização: 2025-11-21*
