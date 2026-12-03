#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
frontend_dir="$project_dir/frontend"
backend_dir="$project_dir/backend"
venv_dir="$project_dir/.venv"
frontend_port=5173
backend_port=7860

# Finder 開啟 Terminal 時，PATH 可能沒有 Homebrew 或 pyenv。
export PATH="$HOME/.pyenv/shims:/opt/homebrew/bin:/usr/local/bin:$PATH"

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

[[ -f "$frontend_dir/package.json" && -f "$backend_dir/app.py" ]] ||
    fail '找不到前端或 backend/。請從完整的 ProfiqAI 倉庫啟動。'

for tool in node npm python3; do
    command -v "$tool" >/dev/null || fail "找不到 $tool，請先安裝再執行。"
done

if command -v lsof >/dev/null; then
    for port in "$frontend_port" "$backend_port"; do
        if lsof -nP -iTCP:"$port" -sTCP:LISTEN -t >/dev/null; then
            fail "連接埠 $port 已被使用，請先停止原本的服務。"
        fi
    done
fi

if [[ ! -x "$frontend_dir/node_modules/.bin/vite" ]]; then
    printf '正在安裝前端套件…\n'
    npm --prefix "$frontend_dir" ci
fi

python_bin="$(command -v python3)"
if [[ -n "${VIRTUAL_ENV:-}" && -x "$VIRTUAL_ENV/bin/python" ]]; then
    python_bin="$VIRTUAL_ENV/bin/python"
elif [[ -x "$backend_dir/.venv/bin/python" ]]; then
    python_bin="$backend_dir/.venv/bin/python"
elif [[ -x "$venv_dir/bin/python" ]]; then
    python_bin="$venv_dir/bin/python"
elif [[ -x "$frontend_dir/.venv/bin/python" ]]; then
    python_bin="$frontend_dir/.venv/bin/python"
fi

if ! "$python_bin" - "$backend_dir/requirements.txt" <<'PY'
from importlib.metadata import distributions
from pathlib import Path
import re
import sys

def normalize(name):
    return re.sub(r"[-_.]+", "-", name).lower()

installed = {normalize(dist.metadata["Name"]) for dist in distributions() if dist.metadata["Name"]}
required = re.findall(r"^([\w.-]+)", Path(sys.argv[1]).read_text(), re.MULTILINE)
sys.exit(not all(normalize(name) in installed for name in required))
PY
then
    printf '正在安裝後端套件到專案的 .venv…\n'
    "$python_bin" -m venv "$venv_dir"
    python_bin="$venv_dir/bin/python"
    "$python_bin" -m pip install -r "$backend_dir/requirements.txt"
fi

exec "$python_bin" "$project_dir/scripts/dev_supervisor.py" "$frontend_port" "$backend_port"
