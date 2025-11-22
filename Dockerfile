# Dockerfile simples para Raspberry Pi 4 com Arch Linux ARM
# Container: Arch Linux ARM + Ollama + PetShop Agent

FROM archlinux/archlinux:latest

LABEL maintainer="IA-LOCAL Project"
LABEL description="Ollama + PetShop Agent for Raspberry Pi 4"
LABEL distro="Arch Linux ARM"

# Atualizar sistema e instalar dependências
RUN pacman -Syu --noconfirm && \
    pacman -S --noconfirm \
    base-devel \
    curl \
    wget \
    ca-certificates \
    procps-ng \
    htop \
    git \
    bash \
    python \
    python-pip \
    && pacman -Scc --noconfirm

# Criar usuário ollama
RUN useradd -m -u 1000 -s /bin/bash ollama && \
    mkdir -p /home/ollama/.ollama && \
    mkdir -p /app && \
    chown -R ollama:ollama /home/ollama /app

# Instalar Ollama
RUN curl -fsSL https://ollama.com/install.sh | sh

# Copiar arquivos do agente
COPY petshop_agent.py /app/
COPY agent_prompt.txt /app/
COPY agent_requirements.txt /app/
COPY start-agent.sh /usr/local/bin/start-agent.sh
RUN chmod +x /usr/local/bin/start-agent.sh && \
    chown -R ollama:ollama /app

# Variáveis de ambiente - Ollama
ENV OLLAMA_HOST=0.0.0.0:11434
ENV OLLAMA_MODELS=/home/ollama/.ollama/models
ENV OLLAMA_KEEP_ALIVE=5m
ENV OLLAMA_MAX_LOADED_MODELS=1
ENV OLLAMA_NUM_PARALLEL=1
ENV OLLAMA_MAX_QUEUE=4
ENV OLLAMA_MAX_VRAM=0
ENV OLLAMA_FLASH_ATTENTION=1

# Variáveis de ambiente - Agente
ENV WEBHOOK_URL=""

# Criar diretórios
RUN mkdir -p /home/ollama/.ollama/models && \
    chown -R ollama:ollama /home/ollama/.ollama

WORKDIR /app

# Portas
EXPOSE 11434 8000

# Health check
HEALTHCHECK --interval=30s --timeout=10s --start-period=90s --retries=3 \
    CMD curl -f http://localhost:11434/api/tags && curl -f http://localhost:8000/health || exit 1

# Iniciar Ollama + Agente
CMD ["/usr/local/bin/start-agent.sh"]
