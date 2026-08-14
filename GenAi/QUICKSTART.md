# 🚀 Quickstart Guide / तुरंत शुरू करने की गाइड

Welcome to **PrivateGPT (Gen AI)**! This project allows you to chat with AI and your private documents directly in your web browser, 100% privately or via cloud LLM APIs.

---

## ⚡ 1-Click Launch (Windows) / 1-क्लिक में शुरू करें

1. Double-click **`run.bat`** (or `START_PROJECT.bat` in the root folder).
2. Your default web browser will automatically open to:
   👉 **[http://localhost:8080/ui/](http://localhost:8080/ui/)**
3. API documentation (Swagger) is available at:
   👉 **[http://localhost:8080/docs](http://localhost:8080/docs)**

---

## ⚙️ Choosing AI Modes / मोड्स का चयन

PrivateGPT supports 3 main modes via `.env` or the interactive launcher (`run.ps1`):

### 1. 🧪 Mock Mode (Default - Zero Setup / बिना किसी API Key के)
- Instant testing, no API keys or big model downloads required.
- Set in `.env`: `PGPT_PROFILES=mock`

### 2. 🌐 OpenAI / Compatible Mode (GPT-4o, DeepSeek, Groq, OpenRouter)
- Connect to OpenAI or any OpenAI-compatible API.
- Edit `.env`:
  ```env
  PGPT_PROFILES=openai
  OPENAI_API_KEY=your_openai_api_key_here
  OPENAI_API_BASE=https://api.openai.com/v1
  PGPT_OPENAI_MODEL=gpt-4o
  ```
- Run `run.bat` or `python -m private_gpt serve`

### 3. 🔒 Ollama Local Mode (100% Private Offline AI)
- Run models completely offline on your own machine with Ollama.
- Install [Ollama](https://ollama.ai) and pull models:
  ```bash
  ollama pull llama3
  ollama pull nomic-embed-text
  ```
- Edit `.env`:
  ```env
  PGPT_PROFILES=ollama
  OLLAMA_API_BASE=http://localhost:11434/v1
  ```

---

## 🛠️ Command Line Usage

Activate virtual environment:
```powershell
# Windows PowerShell
.\.venv\Scripts\Activate.ps1
python -m private_gpt serve

# Windows Command Prompt
.venv\Scripts\activate.bat
python -m private_gpt serve

# Linux / macOS
source .venv/bin/activate
python -m private_gpt serve
```
