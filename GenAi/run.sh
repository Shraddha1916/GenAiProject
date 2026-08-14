#!/usr/bin/env bash
set -e

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"
cd "$DIR"

if [ -f ".venv/bin/python" ]; then
    PYTHON_EXE=".venv/bin/python"
else
    PYTHON_EXE="python3"
fi

export PGPT_PROFILES="${PGPT_PROFILES:-mock}"

echo "======================================================================"
echo "                PrivateGPT - Web AI Assistant"
echo "======================================================================"
echo "Active Profile: $PGPT_PROFILES"
echo "Web UI:         http://localhost:8080/ui/"
echo "API Docs:       http://localhost:8080/docs"
echo "======================================================================"

# Open browser if on macOS or Linux with xdg-open
if command -v xdg-open > /dev/null; then
    (sleep 2 && xdg-open "http://localhost:8080/ui/") &
elif command -v open > /dev/null; then
    (sleep 2 && open "http://localhost:8080/ui/") &
fi

exec "$PYTHON_EXE" -m private_gpt serve
