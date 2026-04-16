#!/usr/bin/env bash
set -euo pipefail

cd frontend

# Trivy should be installed by bootstrap.sh
if ! command -v trivy &> /dev/null; then
  echo "Error: trivy is required but not found in PATH"
  echo "Install with: curl -sfL https://raw.githubusercontent.com/aquasecurity/trivy/main/contrib/install.sh | sh -s -- -b /usr/local/bin"
  exit 1
fi

# Scan for HIGH and CRITICAL vulnerabilities in dependencies
trivy fs --severity HIGH,CRITICAL --scanners vuln --exit-code 1 ./
