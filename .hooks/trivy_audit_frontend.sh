#!/usr/bin/env bash
set -euo pipefail

cd frontend

if ! command -v trivy &> /dev/null; then
  echo "ERROR: trivy is not installed. Install with: brew install trivy" >&2
  exit 1
fi

# Scan for MEDIUM, HIGH, and CRITICAL vulnerabilities in dependencies
trivy fs --severity MEDIUM,HIGH,CRITICAL --scanners vuln --exit-code 1 ./
