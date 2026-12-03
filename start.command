#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
frontend_dir="$project_dir/frontend"
backend_dir="$project_dir/backend"
venv_dir="$project_dir/.venv"
frontend_url="http://localhost:5173"
backend_url="http://127.0.0.1:7860"

# Finder 開啟 Terminal 時，PATH 可能沒有 Homebrew 或 pyenv。
export PATH="$HOME/.pyenv/shims:/opt/homebrew/bin:/usr/local/bin:$PATH"

fail() {
    printf '%s\n' "$*" >&2
    exit 1
}

[[ -f "$frontend_dir/package.json" && -f "$backend_dir/app.py" ]] ||
    fail '找不到前端或 backend/。請從完整的 ProfiqAI 倉庫啟動。'

for tool in node npm python3 curl; do
    command -v "$tool" >/dev/null || fail "找不到 $tool，請先安裝再執行。"
done

if command -v lsof >/dev/null; then
    for port in 5173 7860; do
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

backend_pid=""
frontend_pid=""
terminal_settings=""

stop_services() {
    for pid in "$frontend_pid" "$backend_pid"; do
        if [[ -n "$pid" ]]; then
            kill "$pid" 2>/dev/null || true
        fi
    done
    for pid in "$frontend_pid" "$backend_pid"; do
        if [[ -n "$pid" ]]; then
            wait "$pid" 2>/dev/null || true
        fi
    done
    frontend_pid=""
    backend_pid=""
}

cleanup() {
    if [[ -n "$terminal_settings" ]]; then
        stty "$terminal_settings" 2>/dev/null || true
    fi
    stop_services
}

trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
trap 'exit 129' HUP

start_services() {
    # 將服務與終端機分到不同的行程群組，由腳本統一通知服務關閉。
    set -m
    (
        cd "$backend_dir"
        exec "$python_bin" -m uvicorn app:app --host 127.0.0.1 --port 7860 --reload
    ) </dev/null &
    backend_pid=$!
    disown -h "$backend_pid" 2>/dev/null || true

    (
        cd "$frontend_dir"
        export VITE_API_BASE_URL="$backend_url"
        exec node node_modules/vite/bin/vite.js --host localhost --port 5173 --strictPort
    ) </dev/null &
    frontend_pid=$!
    disown -h "$frontend_pid" 2>/dev/null || true
    set +m
}

monitor_services() {
    local ready=false ready_before=$((SECONDS + 60)) key

    while kill -0 "$backend_pid" 2>/dev/null && kill -0 "$frontend_pid" 2>/dev/null; do
        if [[ "$ready" == false ]]; then
            if curl -fsS --max-time 1 "$backend_url/health" >/dev/null 2>&1 &&
                curl -fsS --max-time 1 "$frontend_url/" >/dev/null 2>&1; then
                ready=true
                printf '\n前端已啟動　%s\n後端已啟動　%s\n\n' "$frontend_url" "$backend_url"
            elif (( SECONDS >= ready_before )); then
                fail '啟動逾時，請查看上方的前後端日誌。'
            fi
        fi

        if [[ -n "$terminal_settings" ]]; then
            if IFS= read -r -n 1 -t 1 key && [[ "$key" == $'\x12' ]]; then
                return
            fi
        else
            sleep 1
        fi
    done

    fail '有服務已停止，正在關閉另一個服務。請查看上方日誌。'
}

if [[ -t 0 ]]; then
    terminal_settings="$(stty -g)"
    stty -icanon -echo
    printf '按 Ctrl+R 重啟前後端，按 Ctrl+C 關閉。\n'
fi

while true; do
    start_services
    monitor_services
    printf '\n正在重啟前後端…\n'
    stop_services
done
