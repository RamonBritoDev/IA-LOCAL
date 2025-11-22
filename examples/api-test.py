#!/usr/bin/env python3
"""
Exemplo de uso da API Ollama com Python
Teste de inferência com o modelo Gemma 3N
"""

import requests
import json
import sys

# Configurações
API_URL = "http://localhost:11434/api/generate"
MODEL = "gemma3n:e4b"

def test_api_health():
    """Testa se a API está respondendo"""
    try:
        response = requests.get("http://localhost:11434/api/tags")
        if response.status_code == 200:
            print("✓ API Ollama está respondendo")
            return True
        else:
            print(f"✗ API retornou status code: {response.status_code}")
            return False
    except requests.exceptions.RequestException as e:
        print(f"✗ Erro ao conectar com API: {e}")
        return False

def list_models():
    """Lista modelos disponíveis"""
    try:
        response = requests.get("http://localhost:11434/api/tags")
        if response.status_code == 200:
            data = response.json()
            print("\n📋 Modelos disponíveis:")
            for model in data.get('models', []):
                print(f"  - {model.get('name', 'N/A')}")
            return True
        return False
    except Exception as e:
        print(f"✗ Erro ao listar modelos: {e}")
        return False

def generate_text(prompt, stream=False):
    """Gera texto usando o modelo"""
    print(f"\n💭 Prompt: {prompt}")
    print("🤖 Gemma 3N: ", end="", flush=True)
    
    payload = {
        "model": MODEL,
        "prompt": prompt,
        "stream": stream,
        "options": {
            "temperature": 0.7,
            "top_p": 0.9,
            "top_k": 40,
            "num_predict": 128
        }
    }
    
    try:
        if stream:
            # Requisição com streaming
            response = requests.post(API_URL, json=payload, stream=True)
            for line in response.iter_lines():
                if line:
                    data = json.loads(line)
                    text = data.get('response', '')
                    print(text, end="", flush=True)
            print()  # Nova linha ao fim
        else:
            # Requisição sem streaming
            response = requests.post(API_URL, json=payload)
            if response.status_code == 200:
                data = response.json()
                print(data.get('response', ''))
                
                # Estatísticas
                print(f"\n📊 Estatísticas:")
                print(f"  - Tempo total: {data.get('total_duration', 0) / 1e9:.2f}s")
                print(f"  - Tempo de modelo: {data.get('load_duration', 0) / 1e9:.2f}s")
                print(f"  - Tokens avaliados: {data.get('eval_count', 0)}")
            else:
                print(f"✗ Erro: {response.status_code}")
                
    except Exception as e:
        print(f"\n✗ Erro na geração: {e}")

def interactive_chat():
    """Chat interativo"""
    print("\n" + "="*50)
    print("  Chat Interativo - Gemma 3N")
    print("  Digite 'sair' para encerrar")
    print("="*50 + "\n")
    
    while True:
        try:
            user_input = input("\n💬 Você: ")
            if user_input.lower() in ['sair', 'exit', 'quit']:
                print("Encerrando chat...")
                break
            
            if user_input.strip():
                generate_text(user_input, stream=True)
                
        except KeyboardInterrupt:
            print("\n\nChat interrompido.")
            break

def main():
    """Função principal"""
    print("="*50)
    print("  IA-LOCAL - Teste de API Python")
    print("  Raspberry Pi 4 + Gemma 3N")
    print("="*50)
    
    # Testar conexão
    if not test_api_health():
        print("\n❌ Falha ao conectar com API. Verifique se o Ollama está rodando.")
        sys.exit(1)
    
    # Listar modelos
    list_models()
    
    # Exemplo de geração simples
    print("\n" + "="*50)
    print("  Teste 1: Geração Simples (sem streaming)")
    print("="*50)
    generate_text("O que é inteligência artificial?", stream=False)
    
    # Exemplo com streaming
    print("\n" + "="*50)
    print("  Teste 2: Geração com Streaming")
    print("="*50)
    generate_text("Explique em uma frase o que é aprendizado de máquina.", stream=True)
    
    # Perguntar se quer chat interativo
    print("\n" + "="*50)
    try:
        choice = input("\n🤔 Deseja iniciar chat interativo? (s/n): ")
        if choice.lower() in ['s', 'sim', 'y', 'yes']:
            interactive_chat()
    except KeyboardInterrupt:
        print("\n\nPrograma encerrado.")
    
    print("\n✅ Testes concluídos!")

if __name__ == "__main__":
    main()
