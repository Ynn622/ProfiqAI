import os
import select
import signal
import subprocess
import sys
import termios
import time
from pathlib import Path
from urllib.request import ProxyHandler, build_opener


def active_groups(services):
    active = []
    for service in services:
        leader_running = service.poll() is None
        try:
            os.killpg(service.pid, 0)
        except ProcessLookupError:
            continue
        except PermissionError:
            # macOS can deny the probe after the group leader has exited.
            if not leader_running:
                continue
        active.append(service.pid)
    return active


def stop_services(services):
    for service in services:
        service.terminate()

    deadline = time.monotonic() + 10
    while groups := active_groups(services):
        if time.monotonic() >= deadline:
            for group in groups:
                try:
                    os.killpg(group, signal.SIGKILL)
                except ProcessLookupError:
                    pass
            try:
                print("服務停止逾時，已送出強制結束訊號。", file=sys.stderr, flush=True)
            except OSError:
                pass
            break
        time.sleep(0.1)

    deadline = time.monotonic() + 2
    while active_groups(services):
        if time.monotonic() >= deadline:
            services.clear()
            return False
        time.sleep(0.1)
    services.clear()
    return True


def is_ready(opener, url):
    try:
        with opener.open(url, timeout=1) as response:
            return response.status == 200
    except OSError:
        return False


def main(frontend_port, backend_port):
    root = Path(__file__).resolve().parent.parent
    frontend_url = f"http://localhost:{frontend_port}"
    backend_url = f"http://127.0.0.1:{backend_port}"
    opener = build_opener(ProxyHandler({}))
    services = []
    stop_signal = None
    terminal = sys.stdin.fileno() if sys.stdin.isatty() else None
    original_settings = None

    def request_stop(signum, _frame=None):
        nonlocal stop_signal
        if stop_signal is None:
            stop_signal = signum

    for signum in (signal.SIGINT, signal.SIGTERM, signal.SIGHUP):
        signal.signal(signum, request_stop)

    try:
        if terminal is not None:
            original_settings = termios.tcgetattr(terminal)
            settings = termios.tcgetattr(terminal)
            settings[3] = (settings[3] & ~(termios.ICANON | termios.ECHO)) | termios.ISIG
            settings[6][termios.VINTR] = b"\x03"
            settings[6][termios.VMIN] = 1
            settings[6][termios.VTIME] = 0
            termios.tcsetattr(terminal, termios.TCSANOW, settings)
            print("按 Ctrl+R 重啟前後端，按 Ctrl+C 關閉。", flush=True)

        while stop_signal is None:
            services.append(subprocess.Popen(
                [sys.executable, "-m", "uvicorn", "app:app", "--host", "127.0.0.1",
                 "--port", backend_port, "--reload", "--timeout-graceful-shutdown", "5"],
                cwd=root / "backend", stdin=subprocess.DEVNULL, start_new_session=True,
            ))
            services.append(subprocess.Popen(
                ["node", "node_modules/vite/bin/vite.js", "--host", "localhost",
                 "--port", frontend_port, "--strictPort"],
                cwd=root / "frontend", stdin=subprocess.DEVNULL, start_new_session=True,
                env={**os.environ, "VITE_API_BASE_URL": backend_url},
            ))
            ready = False
            deadline = time.monotonic() + 60
            while stop_signal is None:
                if any(service.poll() is not None for service in services):
                    print("有服務已停止，正在關閉另一個服務。請查看上方日誌。", file=sys.stderr)
                    return 1
                if not ready:
                    ready = is_ready(opener, f"{backend_url}/health") and is_ready(opener, frontend_url)
                    if ready:
                        print(f"\n前端已啟動　{frontend_url}\n後端已啟動　{backend_url}\n", flush=True)
                    elif time.monotonic() >= deadline:
                        print("啟動逾時，請查看上方的前後端日誌。", file=sys.stderr)
                        return 1

                if terminal is None:
                    time.sleep(0.25)
                elif select.select([terminal], [], [], 0.25)[0]:
                    try:
                        keys = os.read(terminal, 64)
                    except OSError:
                        keys = b""
                    if not keys:
                        request_stop(signal.SIGHUP)
                    elif b"\x12" in keys:
                        break

            if stop_signal is None:
                print("\n正在重啟前後端…", flush=True)
                if not stop_services(services):
                    print("服務尚未完全關閉，已停止重啟。", file=sys.stderr)
                    return 1
        return 128 + stop_signal
    finally:
        if original_settings is not None:
            try:
                termios.tcsetattr(terminal, termios.TCSANOW, original_settings)
            except termios.error:
                pass
        stop_services(services)


if __name__ == "__main__":
    raise SystemExit(main(*sys.argv[1:]))
