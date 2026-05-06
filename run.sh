#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")" && pwd)"
PID_DIR="$ROOT/.pids"
mkdir -p "$PID_DIR"

# Stop any already-running managed processes
"$ROOT/stop.sh" 2>/dev/null || true

# Also free the ports if something else is holding them
for port in 3501 3500; do
  pid=$(lsof -ti tcp:"$port" 2>/dev/null || true)
  if [ -n "$pid" ]; then
    echo "Freeing port $port (PID $pid)..."
    kill "$pid" 2>/dev/null || true
    sleep 0.5
  fi
done

# Backend
echo "Starting backend..."
bun --cwd "$ROOT/backend" src/main.ts > "$PID_DIR/backend.log" 2>&1 &
echo $! > "$PID_DIR/backend.pid"
echo "  backend PID $(cat "$PID_DIR/backend.pid") → http://localhost:3501"

# Frontend
echo "Starting frontend..."
bun run --cwd "$ROOT/frontend" next dev --port 3500 > "$PID_DIR/frontend.log" 2>&1 &
echo $! > "$PID_DIR/frontend.pid"
echo "  frontend PID $(cat "$PID_DIR/frontend.pid") → http://localhost:3500"

echo ""
echo "Logs: .pids/backend.log  .pids/frontend.log"
echo "Stop: ./stop.sh"
