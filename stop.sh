#!/usr/bin/env bash

ROOT="$(cd "$(dirname "$0")" && pwd)"
PID_DIR="$ROOT/.pids"

stop_pid() {
  local name="$1"
  local pidfile="$PID_DIR/$name.pid"
  [ -f "$pidfile" ] || return 0

  local pid
  pid=$(cat "$pidfile")
  rm -f "$pidfile"

  kill -0 "$pid" 2>/dev/null || return 0

  kill -TERM "$pid" 2>/dev/null || true
  sleep 1
  kill -0 "$pid" 2>/dev/null && kill -KILL "$pid" 2>/dev/null || true
  echo "Stopped $name (PID $pid)"
}

stop_pid backend
stop_pid frontend
