#!/usr/bin/env bash
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

echo "======================================================================"
echo "                PrivateGPT Setup"
echo "======================================================================"

command -v python3 >/dev/null 2>&1 || { echo "Python 3 is required but not installed."; exit 1; }

python3 -m pip install uv --quiet

uv sync --extra ingest --extra tools --extra llm-openai --extra llm-openai-compatible --extra embedding-openai --extra embedding-openai-compatible --extra vectorstore-qdrant

if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "[INFO] Created .env from template."
fi

chmod +x run.sh

echo "======================================================================"
echo "Setup complete! Run ./run.sh to start PrivateGPT."
echo "======================================================================"
