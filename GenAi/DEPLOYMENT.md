# 🚢 Deployment Guide / डिप्लॉयमेंट गाइड

This guide covers deploying PrivateGPT across Docker, Cloud PaaS (Render, Railway, Fly.io), and Linux VPS / Virtual Machines.

---

## 1. 🐳 Docker Compose Deployment (Recommended)

### Option A: Standard Production (PrivateGPT + Qdrant Vector DB)

1. Make sure Docker and Docker Compose are installed on your server.
2. Edit `.env` with your API keys and configuration:
   ```env
   PGPT_PROFILES=openai
   OPENAI_API_KEY=sk-...
   PORT=8080
   ```
3. Run:
   ```bash
   docker compose up -d --build
   ```
4. Access the Web UI at `http://your-server-ip:8080/ui/`.

---

### Option B: 100% Offline Local AI (PrivateGPT + Ollama + Qdrant)

Run a fully self-contained offline stack with Ollama container:
```bash
docker compose -f docker-compose.ollama.yml up -d
```
Download models into the running Ollama container:
```bash
docker exec -it private-gpt-ollama-service ollama pull llama3
docker exec -it private-gpt-ollama-service ollama pull nomic-embed-text
```
Access at `http://localhost:8080/ui/`.

---

## 2. ☁️ Cloud PaaS Deployment (Render / Railway / Fly.io)

### Render.com
1. Connect your GitHub repository to Render.
2. Click **New +** -> **Web Service**.
3. Choose **Docker** environment using `Dockerfile.simple` (or connect via `render.yaml` Blueprint).
4. Set Environment Variables:
   - `PORT`: `8080`
   - `PGPT_PROFILES`: `openai` (or `mock`)
   - `OPENAI_API_KEY`: `your_key`
5. Click **Deploy**.

---

### Railway.app
1. Create a new project from your GitHub repository.
2. Railway detects `Dockerfile.simple` or `Procfile`.
3. Under **Variables**, add `OPENAI_API_KEY` and `PGPT_PROFILES=openai`.
4. Expose port `8080` or use Railway's `$PORT` environment variable.

---

### Fly.io
1. Install Fly CLI: `flyctl`
2. Run:
   ```bash
   fly launch
   fly deploy
   ```
3. Set secrets:
   ```bash
   fly secrets set OPENAI_API_KEY=your_key PGPT_PROFILES=openai
   ```

---

## 3. 🖥️ Linux VPS / Ubuntu Server Deployment (Systemd Service)

1. Clone repo and install Python 3.11 & uv:
   ```bash
   sudo apt update && sudo apt install -y python3.11 python3.11-venv curl
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```
2. Setup environment:
   ```bash
   cd GenAi
   uv sync --extra ingest --extra tools --extra llm-openai --extra llm-openai-compatible --extra embedding-openai --extra embedding-openai-compatible --extra vectorstore-qdrant
   cp .env.example .env
   ```
3. Create Systemd Service `/etc/systemd/system/private-gpt.service`:
   ```ini
   [Unit]
   Description=PrivateGPT Web Application
   After=network.target

   [Service]
   User=www-data
   WorkingDirectory=/var/www/GenAi
   Environment="PATH=/var/www/GenAi/.venv/bin:/usr/local/bin:/usr/bin"
   EnvironmentFile=/var/www/GenAi/.env
   ExecStart=/var/www/GenAi/.venv/bin/python -m private_gpt serve
   Restart=always
   RestartSec=5

   [Install]
   WantedBy=multi-user.target
   ```
4. Enable and start:
   ```bash
   sudo systemctl daemon-reload
   sudo systemctl enable --now private-gpt
   ```
5. Configure Nginx Reverse Proxy:
   ```nginx
   server {
       listen 80;
       server_name your-domain.com;

       location / {
           proxy_pass http://127.0.0.1:8080;
           proxy_set_header Host $host;
           proxy_set_header X-Real-IP $remote_addr;
           proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
           proxy_set_header X-Forwarded-Proto $scheme;
           proxy_buffering off;
           proxy_read_timeout 300s;
       }
   }
   ```
