# 🍓 Guia de Emulação ARM64

## O que é isso?

Este projeto agora suporta **emular um Raspberry Pi 4 ARM64** dentro do seu PC x86_64 usando **QEMU**.

## 🔄 Duas Formas de Uso

### Opção 1: Nativo x86_64 (Mais Rápido)
```bash
./scripts/init.sh
```
- ✅ Roda no seu PC normalmente
- ✅ **MUITO mais rápido**
- ✅ Ótimo para desenvolvimento e testes
- ❌ Não simula o Raspberry Pi real

### Opção 2: Emulado ARM64 (Simula Raspberry Pi)
```bash
./scripts/init-arm64.sh
```
- ✅ **Emula exatamente** o Raspberry Pi 4
- ✅ Testa arquitetura ARM64 (aarch64)
- ✅ Usa QEMU para emulação
- ❌ **20-40x mais lento** que nativo
- ⚠️  Build pode levar 20-40 minutos

## 📊 Comparação

| Aspecto | Nativo x86_64 | Emulado ARM64 |
|---------|---------------|---------------|
| **Velocidade** | ⚡ Muito rápido | 🐢 Muito lento |
| **Build** | ~2-5 minutos | ~20-40 minutos |
| **Inferência** | 5-15 segundos | 60-300 segundos |
| **Arquitetura** | x86_64 | aarch64 (ARM64) |
| **Simula Raspberry** | ❌ Não | ✅ Sim |
| **Uso** | Desenvolvimento | Testes finais |

## 🛠️ Como Funciona a Emulação?

1. **QEMU**: Emulador que traduz instruções ARM64 para x86_64
2. **binfmt_misc**: Kernel module que intercepta binários ARM64
3. **Docker platform**: Força o uso de imagens ARM64
4. **MultiArch**: Suporte multi-arquitetura do Docker

## 📝 Passo a Passo - Emulação ARM64

### 1. Configure QEMU (automático no script)
```bash
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
```

### 2. Execute o script ARM64
```bash
cd /home/rarosh/IA-LOCAL
./scripts/init-arm64.sh
```

### 3. Aguarde o build
⏱️ Pode levar **20-40 minutos** na primeira vez!

### 4. Verifique a arquitetura
```bash
# Verificar arquitetura do container
docker-compose exec ollama uname -m
# Deve retornar: aarch64
```

## 🔍 Verificando a Emulação

```bash
# Host (seu PC)
uname -m
# Resultado: x86_64

# Container (emulado)
docker-compose exec ollama uname -m  
# Resultado: aarch64  ✅ ARM64!
```

## ⚙️ Configuração ARM64

O arquivo `docker-compose.yml` foi modificado:

```yaml
services:
  ollama:
    platform: linux/arm64  # ← Força ARM64
    build:
      platforms:
        - linux/arm64      # ← Build para ARM64
```

## 🎯 Quando Usar Cada Opção?

### Use **Nativo x86_64** quando:
- ✅ Desenvolvimento rápido
- ✅ Testes de API
- ✅ Experimentação
- ✅ Não importa a arquitetura

### Use **Emulado ARM64** quando:
- ✅ Testar antes de deploy no Raspberry Pi real
- ✅ Validar compatibilidade ARM64
- ✅ Depurar problemas específicos de arquitetura
- ✅ Garantir que funciona no hardware final

## 💡 Dicas

### Acelerar a Emulação
- Use SSD ao invés de HD
- Aloque mais CPU cores
- Feche outros programas

### Reduzir Tempo de Build
```bash
# Remover cache se der problema
docker system prune -a

# Build sem cache
docker-compose build --no-cache
```

### Monitorar Performance
```bash
# Ver uso de CPU durante emulação
htop

# Monitor do projeto
./scripts/monitor.sh
```

## 🐛 Troubleshooting

### Build muito lento?
> **Normal!** Emulação ARM64 em x86_64 é 20-40x mais lenta.

### Erro "exec format error"?
```bash
# Reinstalar QEMU
docker run --rm --privileged multiarch/qemu-user-static --reset -p yes
```

### Container não inicia?
```bash
# Verificar logs
docker-compose logs

# Verificar arquitetura
docker-compose exec ollama uname -m
```

## 📚 Mais Informações

- [QEMU Documentation](https://www.qemu.org/docs/master/)
- [Docker Multi-Platform](https://docs.docker.com/build/building/multi-platform/)
- [binfmt_misc](https://docs.kernel.org/admin-guide/binfmt-misc.html)

---

**Desenvolvido para simular Raspberry Pi 4 ARM64 em ambiente x86_64**
